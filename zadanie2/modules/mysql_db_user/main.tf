#/modules/mysql_db_user/main.tf  

#Модуль умеет создавать mysql пользователя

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

#Создание базы данных внутри существующего кластера
resource "yandex_mdb_mysql_database_v2" "this" {
  #ID кластера, в котором создаётся БД.
  cluster_id = var.cluster_id

  #Имя базы данных
  name = var.database_name
}

#Создание пользователя MySQL
resource "yandex_mdb_mysql_user" "this" {
  #ID кластера, в котором создаётся пользователь.
  cluster_id = var.cluster_id

  #Имя пользователя
  name = var.user_name

  #Пароль пользователя
  password = var.user_password

  #Права пользователя на созданную БД
  permission {
    database_name = yandex_mdb_mysql_database_v2.this.name
    roles         = ["ALL"]
  }
}