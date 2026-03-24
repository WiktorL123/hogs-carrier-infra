# HOGS Carrier Infra

Repozytorium zawiera konfigurację infrastruktury (proxy + bazy + usługi pomocnicze) oraz aplikacji uruchamianych przez Docker Compose.

## Wymagania

- Docker + Docker Compose v2
- Dostęp do obrazów w `ghcr.io/hogs-inz/...`

## Szybki start (lokalnie lub na serwerze)

### 1. Utwórz sieci Docker

Compose używa zewnętrznych sieci `backend_net` i `vps_net`, więc trzeba je stworzyć ręcznie (raz):

```bash
docker network create backend_net
docker network create vps_net
```

### 2. Przygotuj pliki `.env`

Każdy stack ma własny plik `.env` w katalogu z compose:

- `infra/compose-infra/.env` — infrastruktura (proxy, bazy, redis, S3)
- `infra/compose-apps/.env` — aplikacje

> **Wskazówka:** Uzupełnij wartości zgodnie ze swoim środowiskiem. Poniżej lista zmiennych oczekiwanych przez pliki compose.

#### Zmienne dla `infra/compose-infra/.env`

```bash
# Proxy
LISTEN_PORT=80
CONTRACT_DOMAIN=
EMAIL_VERIFY_DOMAIN=
API_CONTRACT_DOMAIN=
API_PANEL_DOMAIN=
API_EMAIL_VERIFY_DOMAIN=
PANEL_DOMAIN=
S3_UI_DOMAIN=

# Mongo - contract
MONGO_CONTRACT_USER=
MONGO_CONTRACT_PASSWORD=
MONGO_CONTRACT_AUTH_DB=
MONGO_CONTRACT_PORT=27017

# Mongo - email verify
MONGO_EMAIL_USER=
MONGO_EMAIL_PASSWORD=
MONGO_EMAIL_AUTH_DB=
MONGO_EMAIL_PORT=27018

# Postgres - panel
POSTGRES_NAME=
POSTGRES_USER=
POSTGRES_PASSWORD=
POSTGRES_PORT=5432

# Redis
REDIS_PASSWORD=
REDIS_PORT=6379

# S3 (MinIO)
S3_API_PORT=9000
S3_CONSOLE_PORT=9001
S3_ACCESS_KEY=
S3_SECRET_KEY=
S3_REGION=
```

#### Zmienne dla `infra/compose-apps/.env`

```bash
# Panel backend (Spring)
POSTGRES_URL=
POSTGRES_USER=
POSTGRES_PASSWORD=
PANEL_SPRING_MAIL_PASS=
PANEL_JWT_SECRET=
PANEL_JWT_EXPIRATION=

# Contract backend (NestJS)
NODE_ENV=production
HOGS_API_BASE_URL=
HOGS_API_LOGIN_URL=
HOGS_API_GET_CONTRACT_URL=
HOGS_API_DOCUMENT_URL=
HOGS_API_COORDINATORS_URL=
HOGS_API_ARS_HASH=
HOGS_API_LOGIN=
HOGS_API_PASSWORD=

REDIS_PASSWORD=
REDIS_HOST=redis
REDIS_PORT=6379
REDIS_CONTRACT_DB=0
CACH_CONTRACT_KEY_PREFIX=
CACHE_CONTRACT_TTL=

MONGO_CONTRACT_URI=
MONGO_CONTRACT_NAME=
MONGO_CONTRACT_PASSWORD=
MONGO_CONTRACT_USER=
MONGO_CONTRACT_AUTH_DB=

S3_ENDPOINT=
S3_ACCESS_KEY=
S3_SECRET_KEY=
S3_BUCKET=

GOOGLE_API_KEY=

# Email verify backend (Spring)
MONGO_EMAIL_URI=
REDIS_EMAIL_DB=1
CACHE_EMAIL_TTL=
CACHE_EMAIL_KEY_PREFIX=
ABSTRACT_API_KEY=
ABSTRACT_BASE_URL=

# Frontendy
CONTRACT_API_URL=
EMAIL_VERIFY_API_URL=
PANEL_API_URL=
```

### 3. Uruchom infrastrukturę

```bash
cd infra/compose-infra

docker compose pull
docker compose up -d
```

### 4. Uruchom aplikacje

```bash
cd ../compose-apps

docker compose pull
docker compose up -d
```

## Podstawowe porty

- **Proxy (nginx):** `LISTEN_PORT` (domyślnie 80)
- **Contract backend:** `4000`
- **Email verify backend:** `8081`
- **Panel backend:** `8080`
- **Frontendy:** `3000`, `3001`, `3002`
- **Mongo:** `MONGO_CONTRACT_PORT`, `MONGO_EMAIL_PORT`
- **Postgres:** `POSTGRES_PORT`
- **Redis:** `REDIS_PORT`
- **MinIO:** `S3_API_PORT` (API), `S3_CONSOLE_PORT` (konsola)

## Aktualizacja (produkcyjne serwery)

Dostępny jest skrypt `deploy.sh`, który wykonuje `git pull` i aktualizuje obrazy:

```bash
./deploy.sh
```

> Skrypt wymaga ustawionych zmiennych `GITHUB_TOKEN` i `VPS_USER` do logowania w `ghcr.io`.

## Troubleshooting

- Sprawdzenie logów:
  ```bash
  docker compose logs -f
  ```
- Sprawdzenie zdrowia usług:
  ```bash
  docker ps
  ```
