# Pruebas unitarias. Uso: scripts/test.ps1 front | back | todo
param([ValidateSet('front', 'back', 'todo')][string]$Parte = 'todo')

$raiz = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)   # doc/scripts → raíz del repo

function Front {
    Write-Host "`n== Pruebas del front (Vitest) ==" -ForegroundColor Cyan
    Push-Location (Join-Path $raiz 'f/mm-ui-tlahtolcalli')
    try { npm test; if ($LASTEXITCODE -ne 0) { throw 'Fallaron las pruebas del front' } } finally { Pop-Location }
}

function Back {
    Write-Host "`n== Pruebas del back (JUnit) ==" -ForegroundColor Cyan
    Push-Location (Join-Path $raiz 'b/ar-cs-tlahtolcalli')
    try { .\mvnw.cmd -B clean test; if ($LASTEXITCODE -ne 0) { throw 'Fallaron las pruebas del back' } } finally { Pop-Location }
}

try {
    if ($Parte -in 'front', 'todo') { Front }
    if ($Parte -in 'back', 'todo') { Back }
} catch {
    Write-Host "`n$_" -ForegroundColor Red
    exit 1
}
