#main.tf

#Подключаем модуль для создания виртуальной машины marketing 
#module "marketing_vm" {

#Путь к локальному модулю ВМ  
#  source = "./modules/vm"

#Имя ВМ и конфигурация
#  vm_name       = "marketing"
#  platform_id   = "standard-v3"
#  cores         = 2
#  memory        = 2
#  core_fraction = 20

#Передаём семейство образов, идентификатор подсети и необходимость внешнего IP

#  image_family = var.marketing_image_family
#  subnet_id    = module.vpc_dev.subnet_ids["ru-central1-a"]
#  nat          = true

#Метки ВМ для обозначения принадлежности к проекту

#  labels = {
#    project = "marketing"
#  }

#Передаём cloud-init в metadata через user-data
#  metadata = {
#    user-data = data.template_file.cloudinit.rendered
#  }
#}

#Подключаем модуль для создания виртуальной машины analytics
#module "analytics_vm" {

#Путь к тому же локальному модулю ВМ
#  source = "./modules/vm"

#Имя ВМ и её аппаратная конфигурация
#  vm_name       = "analytics"
#  platform_id   = "standard-v3"
#  cores         = 2
#  memory        = 2
#  core_fraction = 20

#Передаём отдельное семейство образов, идентификатор подсети и необходимость внешнего IP
#  image_family = var.analytics_image_family
#  subnet_id    = module.vpc_dev.subnet_ids["ru-central1-a"]
#  nat          = true

#Метки ВМ для обозначения принадлежности к проекту
#  labels = {
#    project = "analytics"
#  }

#Передаём cloud-init в metadata через user-data
#  metadata = {
#    user-data = data.template_file.cloudinit.rendered
#  }
#}

#Подключаем модуль VPC для production    

#module "vpc_prod" {
#  source   = "./modules/vpc"
#  env_name = "production"

#Создаём подсети во всех трёх зонах доступности
#  subnets = [
#    { zone = "ru-central1-a", cidr = "10.0.1.0/24" },
#    { zone = "ru-central1-b", cidr = "10.0.2.0/24" },
#    { zone = "ru-central1-d", cidr = "10.0.3.0/24" },
#  ]
#}


#Подключаем модуль VPC для develop
#module "vpc_dev" {
#  source   = "./modules/vpc"
#  env_name = "develop"

#Для develop создаём одну подсеть в ru-central1-a
#  subnets = [
#    { zone = "ru-central1-a", cidr = "10.0.11.0/24" },
#  ]
#}

########################################
# VPC для MySQL-кластера
########################################

#module "vpc_mysql" {
# source   = "./modules/vpc"
#  env_name = "mysql"
#
#  subnets = [
#    #Первая подсеть для single-host режима
#    { zone = "ru-central1-a", cidr = "10.10.1.0/24" },
#
#    #Вторая подсеть понадобится когда переключим mysql_ha = true
#    { zone = "ru-central1-b", cidr = "10.10.2.0/24" },
#  ]
#}

########################################
# MySQL cluster
########################################

#module "mysql_cluster" {
#  source = "./modules/mysql_cluster"
#
#  #Имя кластера
#  name = "example"
#
#  #ID сети, в которой создаётся кластер
#  network_id = module.vpc_mysql.network_id

#  #Управление количеством хостов:
#  #false -> 1 хост
#  #true  -> 2 хоста
#  ha = var.mysql_ha

#  #Передаём два возможных хоста. Модуль сам выберет 1 или 2 в зависимости от ha
#  hosts = [
#    {
#      zone      = "ru-central1-a"
#      subnet_id = module.vpc_mysql.subnet_ids["ru-central1-a"]
#    },
#    {
#      zone      = "ru-central1-b"
#      subnet_id = module.vpc_mysql.subnet_ids["ru-central1-b"]
#    }
#  ]
#}

########################################
# Database + user
########################################

#module "mysql_db_user" {
#  source = "./modules/mysql_db_user"
#
#  #ID кластера, созданного модулем mysql_cluster
#  cluster_id = module.mysql_cluster.cluster_id
#
#  #Имя БД
#  database_name = "test"
#
#  #Имя пользователя
#  user_name = "app"
#
#  #Пароль пользователя
#  user_password = var.mysql_user_password
#}


#Создаём виртуальную сеть Yandex Cloud
#resource "yandex_vpc_network" "develop" {
#name = "develop"
#}

#Создаём подсеть в зоне доступности ru-central1-a для обеих ВМ
#resource "yandex_vpc_subnet" "develop" {
#  name           = "develop-ru-central1-a"
#  zone           = var.default_zone
#  network_id     = yandex_vpc_network.develop.id
#  v4_cidr_blocks = ["10.0.1.0/24"]
#}

#Подключим модуль VPC  
#module "vpc_dev" {
#  source   = "./modules/vpc"
#  env_name = "develop"
#  zone     = var.default_zone
#  cidr     = "10.0.1.0/24"
#}  

########################################
# S3 bucket
########################################

#module "s3_bucket" {
#  source = "git::https://github.com/terraform-yc-modules/terraform-yc-s3.git"
#
#  bucket_name = var.s3_bucket_name
#  folder_id   = var.folder_id
#}
