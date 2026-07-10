#cloud-config

#Создаем пользователя, под которым будет работать Ansible
users:
  - name: yc-user
    groups: sudo
    shell: /bin/bash
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    ssh_authorized_keys:
      - ${ssh_public_key}

#Обновляем пакеты при первом запуске ВМ
package_update: true
package_upgrade: true