#modules/vm/variables.tf 

#Имя ВМ
variable "vm_name" {
  type = string
}

#Идентификатор платформы
variable "platform_id" {
  type = string
}

#Количество vCPU
variable "cores" {
  type = number
}

#Объём оперативной памяти в ГБ
variable "memory" {
  type = number
}

#Гарантированная доля CPU
variable "core_fraction" {
  type = number
}

#Семейство образов, на основе которого создаётся ВМ
variable "image_family" {
  type = string
}

#Идентификатор подсети, в которой будет создана ВМ
variable "subnet_id" {
  type = string
}

#Признак назначения внешнего IP-адреса
variable "nat" {
  type = bool
}

# Метаданные виртуальной машины. Сюда передаётся cloud-init через user-data
variable "metadata" {
  type = map(string)
}

#Labels для маркировки виртуальной машины
variable "labels" {
  type = map(string)
}