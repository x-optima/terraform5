#/modules/vpc/main.tf 

#Модуль умеет создавать одну сеть и подсеть по заданному описанию

#Внутри модуля используется провайдер Yandex Cloud
terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      version = "0.213.0"
    }
  }
  required_version = ">= 1.5.0"
}

# Создаём виртуальную сеть Yandex Cloud  для указанного окружения
resource "yandex_vpc_network" "this" {
  name = "${var.env_name}-network"
}

# Преобразуем список подсетей в map чтобы использовать for_each. Ключ - имя зоны
locals {
  subnets_map = {
    for subnet in var.subnets :
    subnet.zone => subnet
  }
}

#Создаём подсети во всех переданных зонах
resource "yandex_vpc_subnet" "this" {
  for_each = local.subnets_map

  #Имя подсети формируется из env_name и зоны
  name = "${var.env_name}-${each.value.zone}"

  #Зона доступности, в которой создаётся подсеть
  zone = each.value.zone

  #Подключаем подсеть к созданной выше сети
  network_id = yandex_vpc_network.this.id

  #CIDR-блок подсети берётся из списка subnets.
  v4_cidr_blocks = [each.value.cidr]
}




#Создаём виртуальную сеть Yandex Cloud
#resource "yandex_vpc_network" "this" {
#  name = var.env_name
#}

#Создаём одну подсеть в указанной зоне
#resource "yandex_vpc_subnet" "this" {
#  name           = "${var.env_name}-${var.zone}"
#  zone           = var.zone
#  network_id     = yandex_vpc_network.this.id
#  v4_cidr_blocks = [var.cidr]
#}

