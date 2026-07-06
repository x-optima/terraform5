#/modules/mysql_db_user/variables.tf  

#ID уже существующего MySQL-кластера
variable "cluster_id" {
  description = "ID MySQL-кластера"
  type        = string
}

#Имя создаваемой базы данных
variable "database_name" {
  description = "Имя базы данных"
  type        = string
}

#Имя пользователя базы данных
variable "user_name" {
  description = "Имя пользователя MySQL"
  type        = string
}

#Пароль пользователя
variable "user_password" {
  description = "Пароль пользователя MySQL"
  type        = string
  sensitive   = true
}