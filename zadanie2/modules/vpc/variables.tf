#/modules/vpc/variables.tf 

#Имя окружения / сети
#variable "env_name" {
#  type        = string
#  description = "Имя сети и префикс подсети"
#}

#Зона доступности
#variable "zone" {
#  type        = string
#  description = "Зона, в которой создаётся подсеть"
#}

#CIDR подсети
#variable "cidr" {
#  type        = string
#  description = "CIDR-блок подсети"
#}

#Имя сети
variable "env_name" {
  description = "Имя сети и префикс подсетей"
  type        = string
}

#Список подсетей
variable "subnets" {
  description = "Список подсетей"
  type = list(object({
    zone = string
    cidr = string
  }))
}