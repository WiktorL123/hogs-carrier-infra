#!/bin/bash
set -e


echo "--- 1. Synchronizacja kodu i logowanie ---"

git pull origin dev 

echo "${GITHUB_TOKEN}" | docker login ghcr.io -u ${VPS_USER} --password-stdin
if [ $? -ne 0 ]; then
    echo "BŁĄD: Logowanie do GHCR nie powiodło się."
    exit 1
fi

echo "--- 2. Aktualizacja aplikacji (Apps) ---"
cd infra/compose-apps/ 

docker compose pull
docker compose up -d --remove-orphans

echo "--- 3. Aktualizacja infrastruktury (Proxy) ---"
cd ../compose-infra/

docker compose pull nginx
docker compose up -d --remove-orphans nginx

echo "--- Deployment zakończony pomyślnie! ---"