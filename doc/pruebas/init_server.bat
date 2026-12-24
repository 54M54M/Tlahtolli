@echo off
:: Arranca front y back en local. Vive en doc\pruebas; las rutas suben a la raíz del repo (..\..).

:: Variables de entorno del back (omakase\env, fuera del repo). Se cargan aquí y las heredan las ventanas que se abren abajo.
:: Formato del archivo: CLAVE=valor por línea; las que empiezan con # se ignoran.
set "ENV_BACK=%~dp0..\..\..\env\ar-cs-local.env"
if not exist "%ENV_BACK%" (
    echo No se encontro el archivo de variables: %ENV_BACK%
    pause
    exit /b 1
)
for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%ENV_BACK%") do set "%%A=%%B"
echo Variables del back cargadas desde %ENV_BACK%

:: ejecucion del servidor frontend (Vite, http://localhost:5173)
start "Tlahtolcalli front" cmd /k "cd /d %~dp0..\..\f\mm-ui-tlahtolcalli && npm run dev"
:: ejecucion del servidor backend (Spring Boot, http://localhost:7575)
start "Tlahtolcalli back" cmd /k "cd /d %~dp0..\..\b\ar-cs-tlahtolcalli && mvnw.cmd spring-boot:run"
