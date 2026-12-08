@echo off
setlocal
cd /d "%~dp0"
where docker >nul 2>&1
if errorlevel 1 (
  echo Installez et ouvrez Docker Desktop pour lancer l'application complete.
  echo Pour voir la boutique sans installation, ouvrez OUVRIR.html.
  pause
  exit /b 1
)
echo Demarrage d'ACTION. Le premier lancement telecharge les dependances.
docker compose up -d --build --wait
if errorlevel 1 (
  echo Demarrage interrompu. Consultez LIRE-EN-PREMIER.txt et docker compose logs.
  pause
  exit /b 1
)
echo Boutique : http://localhost:3030
echo Vos acces administrateur sont dans .action-local\ACCES-LOCAL.txt
start "" http://localhost:3030
pause
