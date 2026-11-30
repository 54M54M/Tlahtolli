# make deploy "mensaje": pruebas front y back → git status → git add . → git commit. El push es manual.
param([Parameter(Mandatory = $true, Position = 0)][string]$Mensaje)

$raiz = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)   # doc/scripts → raíz del repo
function Paso($n, $texto) { Write-Host "`n[$n/5] $texto" -ForegroundColor Cyan }
function Alto($texto) { Write-Host "`n$texto" -ForegroundColor Red; exit 1 }

Paso 1 'Pruebas del front'
& (Join-Path $PSScriptRoot 'test.ps1') front
if ($LASTEXITCODE -ne 0) { Alto 'Se detuvo: fallaron las pruebas del front. No se hizo commit.' }

Paso 2 'Pruebas del back'
& (Join-Path $PSScriptRoot 'test.ps1') back
if ($LASTEXITCODE -ne 0) { Alto 'Se detuvo: fallaron las pruebas del back. No se hizo commit.' }

Paso 3 'git status'
git -C $raiz status --short
if ($LASTEXITCODE -ne 0) { Alto 'git status falló.' }

Paso 4 'git add .'
git -C $raiz add .
if ($LASTEXITCODE -ne 0) { Alto 'git add falló.' }

Paso 5 "git commit -m `"$Mensaje`""
git -C $raiz commit -m $Mensaje
if ($LASTEXITCODE -ne 0) { Alto 'No se hizo el commit (¿no había cambios?).' }

Write-Host "`nListo. Falta el push: git push" -ForegroundColor Green
