@echo off
:: ejecucion del servidor frontend (Vite, http://localhost:5173)
start "Tlahtolcalli front" cmd /k "cd /d %~dp0f\mm-ui-tlahtolcalli && npm run dev"
:: ejecucion del servidor backend (Spring Boot, http://localhost:7575)
start "Tlahtolcalli back" cmd /k "cd /d %~dp0b\ar-cs-tlahtolcalli && mvnw.cmd spring-boot:run"
