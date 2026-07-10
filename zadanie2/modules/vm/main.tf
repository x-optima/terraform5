#/modules/vm/main.tf 

#Модуль умеет создавать одну витруальную машину по заданному описанию

#Внутри модуля используется провайдер Yandex Cloud
terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      version = "0.213.0"
    }
  }
  required_version = ">= 1.12.0"
}

#Идентификатор образа по семейству образов
data "yandex_compute_image" "image" {
  family = var.image_family
}

#Создаём виртуальную машину
resource "yandex_compute_instance" "vm" {
#checkov:skip=CKV_YC_2: Public IP is intentionally enabled for educational demo access
#checkov:skip=CKV_YC_11: Security groups are not used in this educational example

  #Имя виртуальной машины
  name = var.vm_name

  #Платформа виртуальной машины
  platform_id = var.platform_id

  #Аппаратные ресурсы ВМ
  resources {
    cores         = var.cores
    memory        = var.memory
    core_fraction = var.core_fraction
  }

  #Загрузочный диск виртуальной машины в качестве базового образа image_id из data source yandex_compute_image
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.image.id
    }
  }

  #Сетевой интерфейс ВМ subnet_id передаётся из корневого модуля. Nat = true включает внешний IP-адрес
  network_interface {
    subnet_id = var.subnet_id
    nat       = var.nat
  }

  #Метаданные ВМ. Сюда передаётся cloud-init через user-data
  metadata = var.metadata

  #Labels используются для маркировки ВМ. project = "marketing" или project = "analytics"
  labels = var.labels
}