#!/usr/bin/env bash
set -Eeuo pipefail

REPO_URL="${1:-https://github.com/death13rule/hw-docker-in-practice.git}"
APP_DIR="/opt/hw-docker-in-practice"

if [[ "${EUID}" -ne 0 ]]; then
    echo "Запусти скрипт от root: sudo bash $0 [URL_ТВОЕГО_FORK]" >&2
    exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
    echo "Docker не установлен. Сначала установи Docker Engine и Compose plugin." >&2
    exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
    echo "Не найден Docker Compose plugin." >&2
    exit 1
fi

if [[ -d "${APP_DIR}/.git" ]]; then
    git -C "${APP_DIR}" pull --ff-only
elif [[ -e "${APP_DIR}" ]]; then
    echo "Каталог ${APP_DIR} уже существует и не является Git-репозиторием." >&2
    exit 1
else
    git clone --branch main --single-branch "${REPO_URL}" "${APP_DIR}"
fi

cd "${APP_DIR}"
docker compose up -d --build
docker compose ps
