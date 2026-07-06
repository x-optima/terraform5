#/modules/vpc/outputs.tf 

#Экспортируем ID созданной сети. Это позволяет использовать network_id в родительском модуле
output "network_id" {
  description = "ID созданной сети"
  value       = yandex_vpc_network.this.id
}

# Экспортируем ID всех подсетей в виде map: ключ — зона (zone), значение — ID подсети
output "subnet_ids" {
  description = "ID созданных подсетей по зонам"
  value = {
    for zone, subnet in yandex_vpc_subnet.this :
    zone => subnet.id
  }
}

# Экспортируем полные объекты подсетей в виде map: ключ — зона, значение — сам ресурс yandex_vpc_subnet.this
output "subnets" {
  description = "Объекты созданных подсетей по зонам"
  value = {
    for zone, subnet in yandex_vpc_subnet.this :
    zone => subnet
  }
}




#Идентификатор сети
#output "network_id" {
#  description = "ID созданной сети"
#  value       = yandex_vpc_network.this.id
#}

#Полная информация о подсети
#output "subnet" {
#  description = "Объект созданной подсети"
#  value       = yandex_vpc_subnet.this
#}

#Идентификатор подсети
#output "subnet_id" {
#  description = "ID созданной подсети"
#  value       = yandex_vpc_subnet.this.id
#}