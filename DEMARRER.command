#!/bin/sh
set -eu
cd "$(dirname "$0")"
if ! command -v docker >/dev/null 2>&1; then
  printf '%s\n' 'L’application complète nécessite Docker Desktop ou Docker Engine avec Compose v2.' 'Pour voir la boutique sans installation, ouvrez OUVRIR.html.'
  exit 1
fi
printf '%s\n' 'Démarrage d’ACTION. Le premier lancement télécharge les dépendances.'
docker compose up -d --build --wait
printf '%s\n' 'Boutique : http://localhost:3030' 'Accès administrateur : .action-local/ACCES-LOCAL.txt, dans le dossier extrait.'
if command -v open >/dev/null 2>&1; then open http://localhost:3030; elif command -v xdg-open >/dev/null 2>&1; then xdg-open http://localhost:3030; fi
