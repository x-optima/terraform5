#/modules/mysql_cluster/variables.tf 

#Имя MySQL кластера
variable "name" {
  description = "Имя кластера Managed MySQL"
  type        = string
}

#ID VPC сети где будет развернут кластер
variable "network_id" {
  description = "ID VPC-сети"
  type        = string
}

#Если false — создаём один хост, иначе.Если true — создаём два хоста для HA
variable "ha" {
  description = "Включить режим высокой доступности"
  type        = bool
  default     = false
}

#Список хостов, которые можно использовать для кластера
#ha = false будет использован только первый элемент
#ha = true будут использованы первые два элемента
variable "hosts" {
  description = "Список хостов MySQL"
  type = list(object({
    zone      = string
    subnet_id = string
  }))
}

#Версия MySQL
variable "mysql_version" {
  description = "Версия MySQL"
  type        = string
  default     = "8.0"
}