#/zadanie6/deploy.sh

#!/usr/bin/env bash

# Сценарий развёртывания:
# 1. Проверка зависимостей
# 2. terraform init
# 3. terraform plan
# 4. terraform apply
# 5. ожидание появления hosts.ini
# 6. проверка SSH-доступности
# 7. запуск Ansible для установки GitLab
# 8. запуск Ansible для установки и регистрации GitLab Runner
#
# Скрипт рассчитан на запуск из каталога zadanie6.

set -euo pipefail

#Базовые переменные
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INVENTORY_FILE="${PROJECT_DIR}/hosts.ini"
ANSIBLE_DIR="${PROJECT_DIR}/ansible"
GITLAB_PLAYBOOK="${ANSIBLE_DIR}/gitlab.yml"
RUNNER_PLAYBOOK="${ANSIBLE_DIR}/runner.yml"

#Цветной вывод для логов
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

#Проверка обязательных команд
require_command() {
  local cmd="$1"

  if ! command -v "$cmd" >/dev/null 2>&1; then
    err "Команда '$cmd' не найдена. Установи её и повтори запуск."
    exit 1
  fi
}

#Проверка обязательных файлов проекта
require_file() {
  local file="$1"

  if [[ ! -f "$file" ]]; then
    err "Не найден обязательный файл: $file"
    exit 1
  fi
}

#Проверка inventory после terraform apply
wait_for_inventory() {
  local timeout=60
  local waited=0

  log "Ожидаю появление файла hosts.ini после terraform apply..."

  while [[ ! -f "$INVENTORY_FILE" ]]; do
    sleep 2
    waited=$((waited + 2))

    if [[ "$waited" -ge "$timeout" ]]; then
      err "Файл hosts.ini не появился за ${timeout} секунд."
      exit 1
    fi
  done

  ok "Файл hosts.ini найден."
}

#Извлечение IP-адресов из inventory
extract_hosts() {
  grep -oP 'ansible_host=\K[0-9.]+' "$INVENTORY_FILE" | sort -u
}

#Проверка SSH-доступности ко всем хостам
wait_for_ssh() {
  local hosts
  hosts="$(extract_hosts || true)"

  if [[ -z "$hosts" ]]; then
    warn "Не удалось извлечь IP из hosts.ini. Пропускаю активную проверку SSH."
    return 0
  fi

  log "Проверяю SSH-доступность созданных ВМ..."

  while read -r host; do
    [[ -z "$host" ]] && continue

    log "Ожидаю SSH на $host ..."

    for _ in $(seq 1 30); do
      if ssh \
        -o StrictHostKeyChecking=no \
        -o UserKnownHostsFile=/dev/null \
        -o ConnectTimeout=5 \
        yc-user@"$host" 'echo ssh-ready' >/dev/null 2>&1; then
        ok "SSH доступен на $host"
        break
      fi

      sleep 10
    done
  done <<< "$hosts"
}

#Выполнение Terraform-этапов
run_terraform() {
  cd "$PROJECT_DIR"

  log "Запускаю terraform fmt ..."
  terraform fmt

  log "Запускаю terraform init ..."
  terraform init

  log "Запускаю terraform validate ..."
  terraform validate

  log "Запускаю terraform plan ..."
  terraform plan

  log "Запускаю terraform apply ..."
  terraform apply -auto-approve

  ok "Terraform apply завершён."
}

#Запуск playbook установки GitLab
run_gitlab_playbook() {
  log "Запускаю Ansible playbook для установки GitLab ..."
  ansible-playbook -i "$INVENTORY_FILE" "$GITLAB_PLAYBOOK"
  ok "Установка GitLab завершена."
}

#Запуск playbook установки/регистрации runner
run_runner_playbook() {
  log "Запускаю Ansible playbook для установки GitLab Runner ..."
  ansible-playbook -i "$INVENTORY_FILE" "$RUNNER_PLAYBOOK"
  ok "Установка GitLab Runner завершена."
}

#Подсказка по token runner
runner_token_hint() {
  warn "Перед установкой runner проверь ansible/vars.yml."
  warn "В vars.yml должны быть корректно заданы:"
  warn "- gitlab_url"
  warn "- gitlab_runner_token"
  warn "- executor/image, если они используются в runner.yml"
  warn "Если token ещё не получен из GitLab UI, runner playbook может завершиться ошибкой."
}
#Разрушение инфраструктуры
destroy_all() {
  cd "$PROJECT_DIR"

  log "Запускаю terraform destroy ..."
  terraform destroy -auto-approve

  ok "Инфраструктура удалена."
}

#Главное меню
main() {
  require_command terraform
  require_command ansible-playbook
  require_command ssh
  require_command grep
  require_command sort

  require_file "${PROJECT_DIR}/main.tf"
  require_file "${PROJECT_DIR}/terraform.tfvars"
  require_file "${PROJECT_DIR}/cloud_init.tpl"
  require_file "$GITLAB_PLAYBOOK"
  require_file "$RUNNER_PLAYBOOK"

  case "${1:-deploy}" in
    deploy)
      run_terraform
      wait_for_inventory
      wait_for_ssh
      run_gitlab_playbook
      runner_token_hint
      run_runner_playbook
      ok "Полный сценарий deploy завершён."
      ;;
    infra)
      run_terraform
      wait_for_inventory
      wait_for_ssh
      ok "Инфраструктура создана без запуска Ansible."
      ;;
    gitlab)
      wait_for_inventory
      wait_for_ssh
      run_gitlab_playbook
      ;;
    runner)
      wait_for_inventory
      wait_for_ssh
      runner_token_hint
      run_runner_playbook
      ;;
    destroy)
      destroy_all
      ;;
    *)
      echo "Использование:"
      echo "  ./deploy.sh deploy   # Terraform + GitLab + Runner"
      echo "  ./deploy.sh infra    # Только Terraform"
      echo "  ./deploy.sh gitlab   # Только playbook GitLab"
      echo "  ./deploy.sh runner   # Только playbook Runner"
      echo "  ./deploy.sh destroy  # Удалить инфраструктуру"
      exit 1
      ;;
  esac
}

main "$@"