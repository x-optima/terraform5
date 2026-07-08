#/zadanie6/variables.tf

# Объявление входных переменных Terraform

#ID облака Yandex Cloud
variable "cloud_id" {
  description = "Yandex Cloud ID"
  type        = string
}

#ID каталога (folder) в Yandex Cloud
variable "folder_id" {
  description = "Yandex Cloud Folder ID"
  type        = string
}

#Зона по умолчанию
variable "default_zone" {
  description = "Default availability zone"
  type        = string
  default     = "ru-central1-a"
}

#Путь до JSON-ключа сервисного аккаунта
variable "service_account_key_file" {
  description = "Path to Yandex Cloud service account key JSON file"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

#Flow
variable "flow" {
  description = "flow"
  type        = string
}