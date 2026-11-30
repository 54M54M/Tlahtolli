# make sonar-up / make sonar-down: SonarQube local en Docker (sonarqube/compose.yml)
param([ValidateSet('up', 'down')][string]$Accion = 'up')

$raiz = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)   # doc/scripts → raíz del repo
$compose = Join-Path $raiz 'doc/sonarqube/compose.yml'

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host 'No se encontró Docker.' -ForegroundColor Red
    Write-Host '  1. Instálalo: winget install Docker.DockerDesktop  (pide reiniciar)'
    Write-Host '  2. Abre Docker Desktop y espera a que diga "Engine running"'
    Write-Host '  3. Abre otra terminal y vuelve a correr: make sonar-up'
    exit 1
}
docker info *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Docker está instalado pero no está corriendo: abre Docker Desktop, espera a "Engine running" y vuelve a intentar.' -ForegroundColor Red
    exit 1
}

if ($Accion -eq 'up') {
    docker compose -f $compose up -d
    if ($LASTEXITCODE -ne 0) { exit 1 }
    Write-Host "`nSonarQube en http://localhost:9000 (tarda 1-2 min en arrancar; la primera vez: admin / admin)" -ForegroundColor Green
} else {
    docker compose -f $compose down
    if ($LASTEXITCODE -ne 0) { exit 1 }
}
