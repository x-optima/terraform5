#/zadanie6/main.tf

# Terraform создает:
# 1) ВМ с GitLab CE
# 2) ВМ с GitLab Runner
# 3) inventory-файл hosts.ini для Ansible

#Читаем образ Ubuntu 22.04 LTS из каталога Yandex Cloud
data "yandex_compute_image" "ubuntu_2204_lts" {
  family = "ubuntu-2204-lts"
}

# ВМ: GitLab Server
resource "yandex_compute_instance" "gitlabserver" {
  name        = "gitlabserver" # имя ВМ в консоли
  hostname    = "gitlabserver" # hostname внутри ОС
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  # Ресурсы 
  resources {
    cores         = 4
    memory        = 8
    core_fraction = 20
  }

  #Системный диск
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_2204_lts.image_id
      type     = "network-hdd"
      size     = 20
    }
  }

  #cloud-init для создания пользователя и SSH-ключа
  metadata = {
    user-data = templatefile("${path.module}/cloud_init.tpl", {
      ssh_public_key = var.ssh_public_key
    })
    serial-port-enable = 1
  }

  scheduling_policy {
    preemptible = true
  }

  #Внешний IP нужен, чтобы открыть GitLab в браузере
  network_interface {
    subnet_id = yandex_vpc_subnet.develop_a.id
    nat       = true
    security_group_ids = [
      yandex_vpc_security_group.gitlabserver.id,
      yandex_vpc_security_group.LAN.id
    ]
  }
}

#ВМ: GitLab Runner
resource "yandex_compute_instance" "gitlabrunner" {
  name        = "gitlabrunner"
  hostname    = "gitlabrunner"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  #Для runner ресурсов можно поменьше
  resources {
    cores         = 4
    memory        = 4
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_2204_lts.image_id
      type     = "network-hdd"
      size     = 15
    }
  }

  metadata = {
    user-data = templatefile("${path.module}/cloud_init.tpl", {
      ssh_public_key = var.ssh_public_key
    })
    serial-port-enable = 1
  }

  scheduling_policy {
    preemptible = true
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.develop_a.id
    nat       = true
    security_group_ids = [
      yandex_vpc_security_group.gitlabserver.id,
      yandex_vpc_security_group.LAN.id
    ]
  }
}

#Генерация inventory для Ansible
resource "local_file" "inventory" {
  content = <<-EOF
[gitlab_servers]
gitlabserver ansible_host=${yandex_compute_instance.gitlabserver.network_interface.0.nat_ip_address}

[gitlab_runners]
gitlabrunner ansible_host=${yandex_compute_instance.gitlabrunner.network_interface.0.nat_ip_address}

[all:vars]
ansible_user=yc-user
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
EOF

  filename = "./hosts.ini"
}