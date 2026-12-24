# Respaldo de la base de Neon y copia en el PostgreSQL local.
#
#   make backup        respaldo de Neon + carga en la base local (tlahtolcalli)
#   make backup-solo   solo el respaldo (.dump), sin tocar la base local
#
# Configuración por variables de entorno (todas opcionales; NEON_HOST se pide si falta):
#   NEON_HOST    host directo de Neon, sin -pooler (ep-xxxx.c-5.us-east-2.aws.neon.tech)
#   NEON_USER    neondb_owner            NEON_DB      neondb
#   BACKUP_DIR   ..\db\respaldos junto al repo (omakase\db\respaldos; fuera del repo: trae datos reales)
#   LOCAL_DB     tlahtolcalli            LOCAL_USER   postgres        LOCAL_PORT   5432
#
# Las contraseñas se piden al correr, no se muestran ni se guardan.
param([string]$Modo = '')

$ErrorActionPreference = 'Stop'

function Get-Conf($nombre, $defecto) {
    $v = [Environment]::GetEnvironmentVariable($nombre)
    if ($v) { $v.Trim() } else { $defecto }
}

function Read-Secreto($texto) {
    $s = Read-Host $texto -AsSecureString
    $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
    try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
}

function Invoke-Pg($exe, [string[]]$argumentos, $paso) {
    & $exe @argumentos
    if ($LASTEXITCODE -ne 0) { throw "Falló: $paso (código $LASTEXITCODE)" }
}

function Find-PgBin {
    $cmd = Get-Command pg_dump -ErrorAction SilentlyContinue
    if ($cmd) { return Split-Path $cmd.Path }
    $base = 'C:\Program Files\PostgreSQL'
    if (Test-Path $base) {
        $dir = Get-ChildItem $base -Directory |
            Where-Object { Test-Path (Join-Path $_.FullName 'bin\pg_dump.exe') } |
            Sort-Object { [int]($_.Name -replace '\D.*$', '') } -Descending |
            Select-Object -First 1
        if ($dir) { return Join-Path $dir.FullName 'bin' }
    }
    throw 'No encuentro pg_dump. Instala PostgreSQL (EDB) o agrega su carpeta bin al PATH.'
}

$bin       = Find-PgBin
$pgDump    = Join-Path $bin 'pg_dump.exe'
$pgRestore = Join-Path $bin 'pg_restore.exe'
$psql      = Join-Path $bin 'psql.exe'
Write-Host "Clientes de PostgreSQL: $bin ($(& $pgDump --version))"

# ── Configuración ────────────────────────────────────────────────────────────
$neonHost = Get-Conf 'NEON_HOST' ''
if (-not $neonHost) { $neonHost = (Read-Host 'Host de Neon (directo, sin -pooler)').Trim() }
if ($neonHost -match '[/?@&:]') { throw 'En NEON_HOST va solo el host (ep-xxxx...neon.tech), no la URL completa.' }
if ($neonHost -match '-pooler') { throw 'El host lleva -pooler. Usa el host directo (Connect con "Connection pooling" desactivado).' }
$neonUser = Get-Conf 'NEON_USER' 'neondb_owner'
$neonDb   = Get-Conf 'NEON_DB' 'neondb'

$dir = Get-Conf 'BACKUP_DIR' (Join-Path $PSScriptRoot '..\..\..\db\respaldos')
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$dir  = (Resolve-Path $dir).Path.TrimEnd('\')
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path.TrimEnd('\')
if (($dir + '\').StartsWith($repo + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw "BACKUP_DIR ($dir) está dentro del repo. El respaldo trae datos reales: usa una carpeta fuera del proyecto."
}

# ── 1. Respaldo de Neon ──────────────────────────────────────────────────────
$dump = Join-Path $dir ("tlahtolcalli_{0}.dump" -f (Get-Date -Format 'yyyy-MM-dd_HHmmss'))
$env:PGPASSWORD = Read-Secreto "Contraseña de Neon ($neonUser)"
$env:PGSSLMODE  = 'require'
try {
    Write-Host "`n[1/4] Respaldo de Neon → $dump"
    Invoke-Pg $pgDump @('-h', $neonHost, '-U', $neonUser, '-d', $neonDb, '-p', '5432',
        '--format=custom', '--no-owner', '--no-acl', '--file', $dump) 'pg_dump desde Neon'
} catch {
    Remove-Item $dump -ErrorAction SilentlyContinue
    throw
} finally {
    Remove-Item Env:PGPASSWORD, Env:PGSSLMODE -ErrorAction SilentlyContinue
}
Write-Host ("Respaldo listo: {0:N0} KB" -f ((Get-Item $dump).Length / 1KB))

if ($Modo -eq 'solo') { Write-Host "`nListo. No se tocó la base local."; return }

# ── 2-4. Copia en el PostgreSQL local ────────────────────────────────────────
$localDb   = Get-Conf 'LOCAL_DB' 'tlahtolcalli'
$localUser = Get-Conf 'LOCAL_USER' 'postgres'
$localPort = Get-Conf 'LOCAL_PORT' '5432'
if ($localDb -notmatch '^[a-z_][a-z0-9_]*$') { throw "LOCAL_DB no válido: $localDb" }
$local = @('-h', 'localhost', '-p', $localPort, '-U', $localUser)

$sql      = Join-Path $dir 'tlahtolcalli.sql'
$sqlLocal = Join-Path $dir 'tlahtolcalli_local.sql'
$env:PGPASSWORD       = Read-Secreto "Contraseña de $localUser (PostgreSQL local)"
$env:PGCLIENTENCODING = 'UTF8'
$env:PGOPTIONS        = '-c client_min_messages=warning'
try {
    Write-Host "`n[2/4] Respaldo → SQL sin las líneas propias de Neon (pg_attver)"
    Invoke-Pg $pgRestore @('--no-owner', '--no-acl', '-f', $sql, $dump) 'pg_restore a SQL'
    $todas  = [IO.File]::ReadAllLines($sql, [Text.Encoding]::UTF8)
    $lineas = [string[]]($todas | Where-Object { $_ -notmatch 'SET \(pg_attver=' })
    [IO.File]::WriteAllLines($sqlLocal, $lineas, (New-Object Text.UTF8Encoding($false)))
    Write-Host "Líneas quitadas: $($todas.Count - $lineas.Count)"

    Write-Host "`n[3/4] Base local '$localDb': se borra y se vuelve a crear"
    Invoke-Pg $psql ($local + @('-d', 'postgres', '-q', '-v', 'ON_ERROR_STOP=1',
        '-c', "drop database if exists $localDb with (force)")) 'borrar la base local'
    Invoke-Pg $psql ($local + @('-d', 'postgres', '-q', '-v', 'ON_ERROR_STOP=1',
        '-c', "create database $localDb")) 'crear la base local'
    Invoke-Pg $psql ($local + @('-d', $localDb, '-q', '-v', 'ON_ERROR_STOP=1',
        '-o', 'NUL', '-f', $sqlLocal)) 'cargar el SQL'

    Write-Host "`n[4/4] Verificación"
    $tablas = & $psql ($local + @('-d', $localDb, '-tA', '-c',
        "select count(1) from information_schema.tables where table_schema = 'public' and table_type = 'BASE TABLE'"))
    if ($LASTEXITCODE -ne 0) { throw 'Falló: contar tablas' }
    $usuarios = & $psql ($local + @('-d', $localDb, '-tA', '-c', 'select count(1) from ta_users'))
    if ($LASTEXITCODE -ne 0) { throw 'Falló: contar usuarios' }
    Write-Host "Tablas: $tablas · Usuarios: $usuarios"
} finally {
    Remove-Item Env:PGPASSWORD, Env:PGCLIENTENCODING, Env:PGOPTIONS -ErrorAction SilentlyContinue
    Remove-Item $sql, $sqlLocal -ErrorAction SilentlyContinue
}

Write-Host "`nListo. Respaldo en $dump y copia en la base local '$localDb'."
