#!/usr/bin/env bash
# make sonar: pruebas con cobertura y análisis de front y back en el SonarQube local.
set -euo pipefail
raiz="$(cd "$(dirname "$0")/../.." && pwd)"   # doc/scripts → raíz del repo
url="${SONAR_HOST_URL:-http://localhost:9000}"
: "${SONAR_TOKEN:?Falta SONAR_TOKEN (SonarQube: My Account > Security > Generate token)}"

echo -e "\n== Front: cobertura y análisis =="
(cd "$raiz/f/mm-ui-tlahtolcalli" && npm run test:coverage && npx --yes @sonar/scan -Dsonar.host.url="$url" -Dsonar.token="$SONAR_TOKEN")

echo -e "\n== Back: cobertura y análisis =="
(cd "$raiz/b/ar-cs-tlahtolcalli" && bash ./mvnw -B clean verify org.sonarsource.scanner.maven:sonar-maven-plugin:sonar \
  -Dsonar.host.url="$url" -Dsonar.token="$SONAR_TOKEN" \
  -Dsonar.projectKey=ar-cs-tlahtolcalli -Dsonar.projectName=ar-cs-tlahtolcalli \
  "-Dsonar.coverage.exclusions=**/entity/**,**/dto/**,**/config/**,**/*Application.java")

echo -e "\nListo: $url/dashboard?id=mm-ui-tlahtolcalli y $url/dashboard?id=ar-cs-tlahtolcalli"
