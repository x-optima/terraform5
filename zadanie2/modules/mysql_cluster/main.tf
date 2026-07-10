#/modules/mysql_cluster/main.tf  


#Модуль умеет создавать mysql кластер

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

#Локальная переменная определяет сколько хостов передавать в кластер:
#1 хост для single-host, 2 хоста для HA-кластера
locals {
  mysql_hosts = var.ha ? {
    for idx, host in slice(var.hosts, 0, 2) :
    "host-${idx + 1}" => host
    } : {
    "host-1" = var.hosts[0]
  }
}

#Создание кластера Managed MySQL
resource "yandex_mdb_mysql_cluster_v2" "this" {
  #Имя кластера
  name = var.name

  #ID сети, в которой размещается кластер
  network_id = var.network_id

  #Тип окружения PRESTABLE
  environment = "PRESTABLE"

  #Версия MySQL
  version = var.mysql_version

  #Описание хостов кластера
  #ha=false сюда попадёт 1 хост
  #ha=true — 2 хоста
  hosts = {
    for key, host in local.mysql_hosts : key => {
      zone             = host.zone
      subnet_id        = host.subnet_id
      assign_public_ip = false
    }
  }

  #Минимальные вычислительные ресурсы.
  resources {
    resource_preset_id = "s2.micro"
    disk_type_id       = "network-ssd"
    disk_size          = 10
  }

  #Защиту от удаления отключаем чтобы потом можно было выполнить terraform destroy
  deletion_protection = false
}