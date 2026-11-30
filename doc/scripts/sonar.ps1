# make sonar: pruebas con cobertura y análisis de front y back en el SonarQube local.
# Antes: make sonar-up y un token en la variable de entorno SONAR_TOKEN (ver doc/pruebas/calidad.md).
$raiz = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)   # doc/scripts → raíz del repo
$url = if ($env:SONAR_HOST_URL) { $env:SONAR_HOST_URL } else { 'http://localhost:9000' }

if (-not $env:SONAR_TOKEN) {
    Write-Host "Falta SONAR_TOKEN. En SonarQube: My Account > Security > Generate token, y luego:" -ForegroundColor Red
    Write-Host '  [Environment]::SetEnvironmentVariable("SONAR_TOKEN", "tu-token", "User")   (y abre otra terminal)'
    exit 1
}

Write-Host "`n== Front: cobertura y análisis ==" -ForegroundColor Cyan
Push-Location (Join-Path $raiz 'f/mm-ui-tlahtolcalli')
try {
    npm run test:coverage; if ($LASTEXITCODE -ne 0) { throw 'Fallaron las pruebas del front' }
    npx --yes @sonar/scan "-Dsonar.host.url=$url" "-Dsonar.token=$env:SONAR_TOKEN"
    if ($LASTEXITCODE -ne 0) { throw 'Falló el análisis del front' }
} catch { Write-Host "`n$_" -ForegroundColor Red; Pop-Location; exit 1 }
Pop-Location

Write-Host "`n== Back: cobertura y análisis ==" -ForegroundColor Cyan
Push-Location (Join-Path $raiz 'b/ar-cs-tlahtolcalli')
try {
    .\mvnw.cmd -B clean verify org.sonarsource.scanner.maven:sonar-maven-plugin:sonar `
        "-Dsonar.host.url=$url" "-Dsonar.token=$env:SONAR_TOKEN" `
        "-Dsonar.projectKey=ar-cs-tlahtolcalli" "-Dsonar.projectName=ar-cs-tlahtolcalli" `
        "-Dsonar.coverage.exclusions=**/entity/**,**/dto/**,**/config/**,**/*Application.java"
    if ($LASTEXITCODE -ne 0) { throw 'Falló el análisis del back' }
} catch { Write-Host "`n$_" -ForegroundColor Red; Pop-Location; exit 1 }
Pop-Location

Write-Host "`nListo: $url/dashboard?id=mm-ui-tlahtolcalli y $url/dashboard?id=ar-cs-tlahtolcalli" -ForegroundColor Green
