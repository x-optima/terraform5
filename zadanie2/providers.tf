#providers.tf

terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "0.213.0"
    }

    template = {
      source  = "hashicorp/template"
      version = "~> 2.2"
    }

    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.0"
    }
  }
 
  required_version = ">=1.12.0"
  
  #Локальный backend
  backend "local" {}


  #Описание backend — где хранится state Terraform. Здесь переводим state в S3‑совместимое хранилище Yandex Object Storage
#  backend "s3" {
    #Имя бакета в Object Storage. В консоли он называется kvn-netology-s3-bucket-2026
#    bucket = "kvn-netology-s3-bucket-2026"

    #Ключ (имя файла) для state внутри бакета. Это будет объект terraform.tfstate в корне бакета
#    key    = "terraform.tfstate"

    #Регион для Yandex Cloud
#    region = "ru-central1"

    #Встроенный механизм блокировок Terraform. Создаёт lock‑файл рядом с state, чтобы не допустить одновременный доступ
#    use_lockfile = true

    #Endpoint для S3‑совместимого API Yandex Object Storage. Без него Terraform будет ходить в AWS, а не в Яндекс
#    endpoints = {
#      s3 = "https://storage.yandexcloud.net"
#    }

    #Флаги совместимости — отключают проверки, специфичные для AWS. Нужны, чтобы Terraform не пытался валидировать регион/аккаунт как в настоящем AWS
#    skip_region_validation      = true
#    skip_credentials_validation = true
#    skip_requesting_account_id  = true
#    skip_s3_checksum            = true
    
#  }
}



provider "yandex" {
  #  token     = var.token
  cloud_id                 = var.cloud_id
  folder_id                = var.folder_id
  zone                     = var.default_zone
  service_account_key_file = pathexpand(var.service_account_key_file)
}


#provider "aws" {
#  access_key                  = var.s3_access_key
#  secret_key                  = var.s3_secret_key
#  region                      = "us-east-1"
#  skip_credentials_validation = true
#  skip_metadata_api_check     = true
#  skip_requesting_account_id  = true
#
#  endpoints {
#    s3 = "https://storage.yandexcloud.net"
#  }

