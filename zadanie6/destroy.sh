#/zadanie6/deploy.sh

#!/usr/bin/env bash


# Скрипт для удаления инфраструктуры
#
# Что делает:
# 1. Проверяет наличие terraform и основных файлов
# 2. Переходит в каталог проекта
# 3. При необходимости выполняет terraform init
# 4. Показывает destroy plan
# 5. Запускает terraform destroy -auto-approve
# 6. Удаляет локальный hosts.ini, если он остался

set -euo pipefail

#Базовые переменные
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INVENTORY_FILE="${PROJECT_DIR}/hosts.ini"

#Цветной вывод
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
  echo -e "${BLUE}[INFO]${NC} $*"
}

ok() {
  echo -e "${GREEN}[OK]${NC} $*"
}

warn() {
  echo -e "${YELLOW}[WARN]${NC} $*"
}

err() {
  echo -e "${RED}[ERROR]${NC} $*"
}


#Проверка команд
require_command() {
  local cmd="$1"

  if ! command -v "$cmd" >/dev/null 2>&1; then
    err "Команда '$cmd' не найдена."
    exit 1
  fi
}

#Проверка файлов
require_file() {
  local file="$1"

  if [[ ! -f "$file" ]]; then
    err "Не найден обязательный файл: $file"
    exit 1
  fi
}

#Инициализация Terraform при необходимости
ensure_init() {
  cd "$PROJECT_DIR"

  if [[ ! -d ".terraform" ]]; then
    warn "Каталог .terraform не найден. Выполняю terraform init ..."
    terraform init
    ok "terraform init завершён."
  else
    log "Каталог .terraform уже существует, повторный init не требуется."
  fi
}

#Удаление инфраструктуры
run_destroy() {
  cd "$PROJECT_DIR"

  log "Показываю предварительный terraform plan -destroy ..."
  terraform plan -destroy

  log "Запускаю terraform destroy ..."
  terraform destroy -auto-approve

  ok "Инфраструктура удалена."
}

#Очистка локальных файлов
cleanup_local_files() {
  if [[ -f "$INVENTORY_FILE" ]]; then
    log "Удаляю локальный файл hosts.ini ..."
    rm -f "$INVENTORY_FILE"
    ok "Файл hosts.ini удалён."
  else
    log "Файл hosts.ini отсутствует, очищать нечего."
  fi
}

#Главная логика
main() {
  require_command terraform
  require_file "${PROJECT_DIR}/main.tf"
  require_file "${PROJECT_DIR}/terraform.tfvars"

  ensure_init
  run_destroy
  cleanup_local_files

  ok "destroy.sh завершил работу."
}

main "$@"