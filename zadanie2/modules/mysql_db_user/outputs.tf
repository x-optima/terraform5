#/modules/mysql_db_user/outputs.tf  

#Имя созданной базы данных
output "database_name" {
  description = "Имя созданной базы данных"
  value       = yandex_mdb_mysql_database_v2.this.name
}

#Имя созданного пользователя
output "user_name" {
  description = "Имя созданного пользователя"
  value       = yandex_mdb_mysql_user.this.name
}