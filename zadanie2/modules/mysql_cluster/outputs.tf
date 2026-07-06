#/modules/mysql_cluster/outputs.tf  

#ID созданного кластера
output "cluster_id" {
  description = "ID MySQL-кластера"
  value       = yandex_mdb_mysql_cluster_v2.this.id
}

#Имя созданного кластера
output "cluster_name" {
  description = "Имя MySQL-кластера"
  value       = yandex_mdb_mysql_cluster_v2.this.name
}