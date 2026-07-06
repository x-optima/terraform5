# Домашнее задание к занятию «Продвинутые методы работы с Terraform»

### Цели задания

1. Научиться использовать модули.
2. Отработать операции state.
3. Закрепить пройденный материал.


### Чек-лист готовности к домашнему заданию

1. Зарегистрирован аккаунт в Yandex Cloud. Использован промокод на грант.
2. Установлен инструмент Yandex CLI.
3. Исходный код для выполнения задания расположен в директории [**04/src**](https://github.com/netology-code/ter-homeworks/tree/main/04/src).
4. Любые ВМ, использованные при выполнении задания, должны быть прерываемыми, для экономии средств.

------
### Внимание!! Обязательно предоставляем на проверку получившийся код в виде ссылки на ваш github-репозиторий!
Убедитесь что ваша версия **Terraform** ~>1.12.0
Пишем красивый код, хардкод значения не допустимы!
------

### Задание 1

1. Возьмите из [демонстрации к лекции готовый код](https://github.com/netology-code/ter-homeworks/tree/main/04/demonstration1) для создания с помощью двух вызовов remote-модуля -> двух ВМ, относящихся к разным проектам(marketing и analytics) используйте labels для обозначения принадлежности.  В файле cloud-init.yml необходимо использовать переменную для ssh-ключа вместо хардкода. Передайте ssh-ключ в функцию template_file в блоке vars ={} .
Воспользуйтесь [**примером**](https://grantorchard.com/dynamic-cloudinit-content-with-terraform-file-templates/). Обратите внимание, что ssh-authorized-keys принимает в себя список, а не строку.
3. Добавьте в файл cloud-init.yml установку nginx. Предоставьте скриншот подключения к консоли и вывод команды sudo nginx -t, скриншот консоли ВМ yandex cloud с их метками. Откройте terraform console и предоставьте скриншот содержимого модуля. Пример: > module.marketing_vm

------
В случае использования MacOS вы получите ошибку "Incompatible provider version" . В этом случае скачайте remote модуль локально и поправьте в нем версию template провайдера на более старую.


<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Переменные облака берём из предыдущего проекта: ***cloud_id***, ***folder_id***,***default_zone***, ***путь к ключу сервисного аккаунта***.  
2) Задаём переменные для доступа на ВМ: ***ssh_public_key***, ***vm_user***, а также ***marketing_image_family*** и ***analytics_image_family*** для разных образов.  
3) Создаём сеть и подсеть. Описываем ресурс ***yandex_vpc_network "develop"***.  
4) Настраиваем ***yandex_vpc_subnet "develop" с CIDR 10.0.1.0/24*** в нужной зоне, чтобы обе ВМ могли подключаться в одну подсеть.  
5) Настраиваем ***cloud-init***.Создаём файл ***cloud-init.yml***. Создаём пользователя ***${vm_user}***, добавляем ему SSH-ключи ***${ssh_keys}***, включаем обновление пакетов и устанавливаем ***nginx***.  
6) Через ***data-блок*** шаблона рендерим этот файл. Подставим реальные значения пользователя и SSH-ключа, и получим готовый текст для ***user-data***.
7) Настраиваем модуль ВМ. В модуле объявляем переменные: ***имя ВМ***, ***платформу***, ***ресурсы (cores, memory, core_fraction)***, ***семейство образа***, ***подсеть***, ***nat***, ***metadata*** и ***labels***.  
8) Настраиваем ***data-блок*** образа по ***image_family*** и создаём ресурс ***yandex_compute_instance***. Используем ***этот образ***, ***подсеть***, ***nat***, ***cloud-init*** в ***metadata*** и метки в ***labels***.  
9) Создаём ВМ для двух проектов через модуль. Вызываем модуль первый раз как ***marketing_vm***: передаём имя ***marketing***, ***ресурсы***, ***семейство образа***, ***подсеть***, ***nat*** и метку ***project = "marketing"***, а также ***cloud-init*** в ***metadata***.  
10) Вызываем модуль второй раз ***как analytics_vm***: аналогично, но с именем ***analytics***, другим семейством образа  и меткой ***project = "analytics"***.   
11) Применяем конфигурацию и проверяем результат.  
12) Подключимся  по SSH на каждую ВМ, проверим установку nginx командой ***sudo nginx -t***. Ok.  
13) Проверим ЛК YC. В консоли YC у ВМ стоят правильные метки. Ok.   
14) Запускаем ***terraform console***.  Вводим ***module.marketing_vm***. Получаем пустой вывод, так как в модуле нет ни одного ***output***. Terraform не видит в модуле ничего, что можно показать как значение в текущем состоянии.  

Файлы root.    
<a href="providers.tf" target="_blank"> providers.tf </a>  
<a href="main.tf" target="_blank"> main.tf </a>  
<a href="variables.tf" target="_blank"> variables.tf </a>  
<a href="locals.tf" target="_blank"> locals.tf </a>  
<a href="cloud-init.yml" target="_blank"> cloud-init.yml </a>  

Файлы модуля vm.    
<a href="./modules/vm/main.tf" target="_blank"> modules/vm/main.tf </a>  
<a href="./modules/vm/variables.tf" target="_blank"> modules/vm/variables.tf </a>  

Скриншоты.  

![Задание 1. Скриншот 1](screenshots/scr1_1.png)  
![Задание 1. Скриншот 2](screenshots/scr1_2.png)  
![Задание 1. Скриншот 3](screenshots/scr1_3.png)  
![Задание 1. Скриншот 4](screenshots/scr1_4.png)  
![Задание 1. Скриншот 5](screenshots/scr1_5.png)  
![Задание 1. Скриншот 6](screenshots/scr1_6.png)  
![Задание 1. Скриншот 7](screenshots/scr1_7.png)  
![Задание 1. Скриншот 8](screenshots/scr1_8.png)  


------

### Задание 2

1. Напишите локальный модуль vpc, который будет создавать 2 ресурса: **одну** сеть и **одну** подсеть в зоне, объявленной при вызове модуля, например: ```ru-central1-a```.
2. Вы должны передать в модуль переменные с названием сети, zone и v4_cidr_blocks.
3. Модуль должен возвращать в root module с помощью output информацию о yandex_vpc_subnet. Пришлите скриншот информации из terraform console о своем модуле. Пример: > module.vpc_dev  
4. Замените ресурсы yandex_vpc_network и yandex_vpc_subnet созданным модулем. Не забудьте передать необходимые параметры сети из модуля vpc в модуль с виртуальной машиной.
5. Сгенерируйте документацию к модулю с помощью terraform-docs.
 
Пример вызова

```
module "vpc_dev" {
  source       = "./vpc"
  env_name     = "develop"
  zone = "ru-central1-a"
  cidr = "10.0.1.0/24"
}
```

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создаём каталог ***./modules/vpc*** и описываем в нём файлы локального модуля: ***main.tf***, ***variables.tf***, ***outputs.tf***, ***README.md***.  
2) Описываем ресурсы сети и подсети в модуле. 
   ***yandex_vpc_network*** - сеть с именем, зависящим от переменной ***var.env_name***.  
   ***yandex_vpc_subnet*** - подсеть с имнем ***(${var.env_name}-${var.zone})***, зоной ***var.zone***, ссылка на созданную сеть ***network_id***, ***v4_cidr_blocks***.  
3) Входные переменные модуля в ***variables.tf*** модуля объявить:  
   ***env_name (string)***  - имя сети/окружения.  
   ***zone (string)***      - зона доступности подсети (***ru-central1-a***).  
4) ***cidr (string)***      - CIDR-блок подсети (***10.0.1.0/24***).  
5) Настроим ***outputs*** модуля:  
   ***output "network_id"***  - возвращает ***yandex_vpc_network.this.id***.  
   ***output "subnet"***      - возвращает ***yandex_vpc_subnet.this***.  
   ***output "subnet_id"***   - возвращает ***yandex_vpc_subnet.this.id***.  
Это нужно, чтобы использовать ***subnet_id*** в других модулях, смотреть модуль через ***terraform console (module.vpc_dev)***.

6) Подключим модуль VPC в корневом ***main.tf***. В корневом  main.tf добавим блок:   

module "vpc_dev" {  
  source   = "./modules/vpc"  
  env_name = "develop"  
  zone     = var.default_zone  
  cidr     = "10.0.1.0/24"  
}  

7) Закомментируем прямые ресурсы сеть и подсеть ***yandex_vpc_network***,  ***yandex_vpc_subnet*** в корневом ***main.tf***,  чтобы они создавались только через модуль vpc.  
8) Передаём ***subnet_id*** из модуля VPC в модуль ВМ. В блоках ***module "marketing_vm"**** и ***module "analytics_vm"*** меняем использование старого ***yandex_vpc_subnet.develop.id*** на ***module.vpc_dev.subnet_id***.
9) Убедимся, что ***subnet_id*** в модуле ВМ теперь берётся из ***output*** модуля vpc. Проверим и применим конфигурацию ***terraform fmt -recursive***, чтобы отформатировать конфигурацию.  
10) Далее ***terraform init*** чтобы новй модуль был найден. Далее, ***terraform validate***, чтобы проверить синтаксис и согласованность модулей.
11) ***terraform apply*** для разворачивания инфраструктуры с использованием нового модуля ***vpc***. Ok.     
12) Проверим модуль ***VPC*** через ***terraform console***.  
13) После ввода ***module.vpc_dev*** видим, что выводится объект с полями ***network_id***, ***subnet, subnet_id***.
14) Cгенерируем документацию при помощи ***terraform-docs*** для модуля ***vpc***. Для этого перейдём в каталог ***./modules/vpc*** запустим ***terraform-docs markdown . >README.md***.  


Файлы root.    
<a href="providers.tf" target="_blank"> providers.tf </a>  
<a href="main.tf" target="_blank"> main.tf </a>  
<a href="variables.tf" target="_blank"> variables.tf </a>  
<a href="locals.tf" target="_blank"> locals.tf </a>  
<a href="cloud-init.yml" target="_blank"> cloud-init.yml </a>  

Файлы модуля vpc.    
<a href="./modules/vpc/main.tf" target="_blank"> modules/vpc/main.tf </a>  
<a href="./modules/vpc/variables.tf" target="_blank"> modules/vpc/variables.tf </a>  
<a href="./modules/vpc/outputs.tf" target="_blank"> modules/vpc/outputs.tf </a>   
<a href="./modules/vpc/README.md" target="_blank"> modules/vpc/README.md </a> 

Скриншоты.  

![Задание 2. Скриншот 1](screenshots/scr2_1.png)  
![Задание 2. Скриншот 2](screenshots/scr2_2.png)  
![Задание 2. Скриншот 3](screenshots/scr2_3.png)  
![Задание 2. Скриншот 4](screenshots/scr2_4.png)  
![Задание 2. Скриншот 5](screenshots/scr2_5.png)  




------

### Задание 3
1. Выведите список ресурсов в стейте.
2. Полностью удалите из стейта модуль vpc.
3. Полностью удалите из стейта модуль vm.
4. Импортируйте всё обратно. Проверьте terraform plan. Значимых(!!) изменений быть не должно.
Приложите список выполненных команд и скриншоты процессы.

## Дополнительные задания (со звёздочкой*)

**Настоятельно рекомендуем выполнять все задания со звёздочкой.**   Они помогут глубже разобраться в материале.   
Задания со звёздочкой дополнительные, не обязательные к выполнению и никак не повлияют на получение вами зачёта по этому домашнему заданию. 

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Чтобы вывести список ресурсов в ***state*** выполним команду ***terraform state list***.  
2) Удалим из ***state*** ресуосы модуля ***vpc*** командами ***terraform state rm module.vpc_dev.yandex_vpc_subnet.this*** и ***terraform state rm module.vpc_dev.yandex_vpc_network.this***.  
3) Проверим состояние командой ***terraform state list***. Видим, что ресурсы удалены.  
4) Повторим действия с ресурсами модуля ***vm***. Используем команды ***terraform state rm module.analytics_vm*** и ***terraform state rm module.marketing_vm***.
5) Видим, что из ресурсов остался только ***data.template_file.cloudinit***.  
6) Теперь импортируем назад ресурсы. Тут нужны идентификаторы сети и подсети из прошлого вывода стейта. Однако я уже один раз удалил и пересоздал инфраструктутру, поэтому ID изменились. Возьмём их из ЛК НС и использем в командах ***terraform import module.vpc_dev.yandex_vpc_network.this enpva312tstnnt5lui0o*** и ***terraform import module.vpc_dev.yandex_vpc_subnet.this e9b7cl45ahb8obri1hb3***. Сеть и подсеть вернулись.  
7) Импортируем ***terraform import module.analytics_vm.yandex_compute_instance.vm fhmplkkvoadsrbc1fjhf*** и ***terraform import module.marketing_vm.yandex_compute_instance.vm fhm4iilsu8gcfv0i1jc9***.  
8) Проверим состояние командой ***terraform state list***. Видим, что ресурсы импортированы. 
9) Проверяем состояние командой ***terraform plan***. Изменений нет.  




Скриншоты.  

![Задание 3. Скриншот 1](screenshots/scr3_1.png)  
![Задание 3. Скриншот 2](screenshots/scr3_2.png)  
![Задание 3. Скриншот 3](screenshots/scr3_3.png)  
![Задание 3. Скриншот 4](screenshots/scr3_4.png)  
![Задание 3. Скриншот 5](screenshots/scr3_5.png)  
![Задание 3. Скриншот 6](screenshots/scr3_6.png)  
![Задание 3. Скриншот 7](screenshots/scr3_7.png)  

------


### Задание 4*

1. Измените модуль vpc так, чтобы он мог создать подсети во всех зонах доступности, переданных в переменной типа list(object) при вызове модуля.  
  
Пример вызова
```
module "vpc_prod" {
  source       = "./vpc"
  env_name     = "production"
  subnets = [
    { zone = "ru-central1-a", cidr = "10.0.1.0/24" },
    { zone = "ru-central1-b", cidr = "10.0.2.0/24" },
    { zone = "ru-central1-c", cidr = "10.0.3.0/24" },
  ]
}

module "vpc_dev" {
  source       = "./vpc"
  env_name     = "develop"
  subnets = [
    { zone = "ru-central1-a", cidr = "10.0.1.0/24" },
  ]
}
```

Предоставьте код, план выполнения, результат из консоли YC.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Переделаем модуль ***vpc*** так, чтобы он принимал список объектов ***subnets*** и создавал по одной подсети на каждый элемент списка через ***for_each***. Для ***for_each*** требуется ***map*** или ***set***, поэтому список объектов нужно преобразовать в ***map*** по ключу ***zone***. Ресурс ***yandex_vpc_subnet*** принимает ***network_id***, ***zone*** и ***v4_cidr_blocks***. CIDR внутри сети должен быть уникальным и не пересекаться с другими подсетями.  
2) В ***modules/vpc/variables.tf*** создадим переменную ***variable "subnets"*** типа ***list(object({ zone, cidr }))***.  
3) Перепишем ***yandex_vpc_subnet*** на ***for_each*** по ***local.subnets_map***.  
4) Обновим outputs модуля vpc на экспорт ID сети, подсетей, и объектов подсетей  виде ***map***.  
5) Обновим корневой main.tf. Настроим ***module "vpc_prod"*** с тремя подсетями a, b, d, ***module "vpc_dev"*** с одной подсетью в ***ru-central1-a***, подключим модули ***marketing_vm*** и ***analytics_vm***, передавая подсеити из модуля.  
6) Закомментируем старые переменные ***zone*** и ***cidr*** из ***modules/vpc/variables.tf***
7) Запускаем ***terraform fmt -recursive***, ***terraform init***, ***terraform validate**. Ok.  
8) Проверим план. ***terraform plan*** показывает создание двух сетей: ***develop-network***, ***production-network***, одной подсети для ***develop*** и трёх подсетей для ***production***, двух ВМ ***analytics*** и ***marketing*** в подсети ***develop-ru-central1-a***.
9) ***terraform apply*** завершается  с ошибкой  квоты на скорость создания внешни[ IP.  
10) В ЛК YC проверим, что созданы только сети и подсети. ВМ не создались, хотя итерацией ранее я их видел.  


Файлы root.    
<a href="main.tf" target="_blank"> main.tf </a>  

Файлы модуля vpc.    
<a href="./modules/vpc/main.tf" target="_blank"> modules/vpc/main.tf </a>  
<a href="./modules/vpc/variables.tf" target="_blank"> modules/vpc/variables.tf </a>  
<a href="./modules/vpc/outputs.tf" target="_blank"> modules/vpc/outputs.tf </a>   
<a href="./Zadanie4_plan.txt" target="_blank"> Terraform plan </a>   


Скриншоты.  

![Задание 4. Скриншот 1](screenshots/scr4_1.png)  
![Задание 4. Скриншот 2](screenshots/scr4_2.png)  
![Задание 4. Скриншот 3](screenshots/scr4_3.png)  
![Задание 4. Скриншот 4](screenshots/scr4_4.png)  
![Задание 4. Скриншот 5](screenshots/scr4_5.png)  

------

### Задание 5*

1. Напишите модуль для создания кластера managed БД Mysql в Yandex Cloud с одним или несколькими(2 по умолчанию) хостами в зависимости от переменной HA=true или HA=false. Используйте ресурс yandex_mdb_mysql_cluster: передайте имя кластера и id сети.
2. Напишите модуль для создания базы данных и пользователя в уже существующем кластере managed БД Mysql. Используйте ресурсы yandex_mdb_mysql_database и yandex_mdb_mysql_user: передайте имя базы данных, имя пользователя и id кластера при вызове модуля.
3. Используя оба модуля, создайте кластер example из одного хоста, а затем добавьте в него БД test и пользователя app. Затем измените переменную и превратите сингл хост в кластер из 2-х серверов.
4. Предоставьте план выполнения и по возможности результат. Сразу же удаляйте созданные ресурсы, так как кластер может стоить очень дорого. Используйте минимальную конфигурацию.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создаем модуль ***mysql_cluster*** для развертывания кластера ***Managed MySQL*** в Yandex Cloud. Модуль принимает имя кластера, ID сети, список хостов и параметр ha, который определяет режим работы: один хост или два хоста.
2) В ***modules/mysql_cluster/variables.tf*** добавляем переменные для имени кластера, сети, списка хостов и режима высокой доступности.  
3) В ***modules/mysql_cluster/main.tf*** через локальную переменную формируем список хостов: при ha = false создаётся один хост, при ha = true - два хоста.  
4) Создаём модуль ***mysql_db_user***, который создаёт БД и пользователя в существующем кластере. Используются ресурсы ***yandex_mdb_mysql_database_v2*** и ***yandex_mdb_mysql_user***.  
5) В корневом ***main.tf*** добавляем VPC сеть и подсети для MySQL, подключаем модули ***mysql_cluster*** и ***mysql_db_user*** для создания кластера ***example***, базы ***test*** и пользователя ***app***.  
6) Сначала кластер разворачиваем в ***single-host*** режиме, затем параметр ***ha*** меняем на ***true***, чтобы перевести кластер в режим с двумя хостами.  
7) Проверяем конфигурацию командами ***terraform fmt -recursive***, ***terraform init***, ***terraform validate*** и ***terraform plan***. План показал создание кластера, базы, пользователя и вспомогательной сетевой инфраструктуры.  
8) Разворачиваем ресурсы командой ***terraform apply*** сначала при ***mysql_ha=false*** в ***terraform.tfvars***. Проверяем создание кластера MySQL в ЛК. Кластер создан с одной ВМ. 
Ok.
9)Разворачиваем ресурсы команды ***terraform plan***, ***terraform apply*** при ***mysql_ha=true*** в ***terraform.tfvars***. Проверяем создание кластера MySQL в ЛК. Кластер создан с двумя ВМ.  Ok.
10) Удаляем ресурсы yesпри помощи ***terraform destroy***.  
11) 
 


Файлы модуля mysql_cluster.    
<a href="./modules/mysql_cluster/main.tf" target="_blank"> modules/mysql_cluster/main.tf </a>  
<a href="./modules/mysql_cluster/variables.tf" target="_blank"> modules/mysql_cluster/variables.tf </a>  
<a href="./modules/mysql_cluster/outputs.tf" target="_blank"> modules/mysql_cluster/outputs.tf </a>   

Файлы модуля mysql_db_user.  
<a href="./modules/mysql_db_user/main.tf" target="_blank"> modules/mysql_db_user/main.tf </a>  
<a href="./modules/mysql_db_user/variables.tf" target="_blank"> modules/mysql_db_user/variables.tf </a>  
<a href="./modules/mysql_db_user/outputs.tf" target="_blank"> modules/mysql_db_user/outputs.tf </a>   

Файлы результата.  
<a href="./Zadanie5_plan.txt" target="_blank"> Terraform plan </a>   

Скриншоты.  

![Задание 5. Скриншот 1](screenshots/scr5_1.png)  
![Задание 5. Скриншот 2](screenshots/scr5_2.png)  
![Задание 5. Скриншот 3](screenshots/scr5_3.png)  
![Задание 5. Скриншот 4](screenshots/scr5_4.png)  
![Задание 5. Скриншот 5](screenshots/scr5_5.png)  
![Задание 5. Скриншот 6](screenshots/scr5_6.png)  
![Задание 5. Скриншот 7](screenshots/scr5_7.png)  
![Задание 5. Скриншот 8](screenshots/scr5_8.png)  

------

### Задание 6*
1. Используя готовый yandex cloud terraform module и пример его вызова(examples/simple-bucket): https://github.com/terraform-yc-modules/terraform-yc-s3 .
Создайте и не удаляйте для себя s3 бакет размером 1 ГБ(это бесплатно), он пригодится вам в ДЗ к 5 лекции.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создадим переменную с именем бакета в корневом ***variables.tf*** и ***terraform.tfvars***.  
2) В ***main.tf*** вызовем модуль  и укажем истоником ***github***.  
3) Добавим описание провайдера aws в файл  ***provides.tf***.  
4) Создадим статитческий ключ доступа к AWS. (идентификатор и секретный ключ). Запишем значения  в ***terraform.tfvars***.  
5) Запускам ***plan***, ***apply***. Проверяем наличие бакета в YC ***Object Storage***. Ok.  


Файлы модуля s3_bucket.    
<a href=".//main.tf" target="_blank"> main.tf </a>  
<a href="./modules/s3_bucket/variables.tf" target="_blank"> variables.tf </a>  
<a href="./providers.tf" target="_blank"> providers.tf </a>   



Скриншоты.  

![Задание 6. Скриншот 1](screenshots/scr6_1.png)  
![Задание 6. Скриншот 2](screenshots/scr6_2.png)  

------

### Задание 7*

1. Разверните у себя локально vault, используя docker-compose.yml в проекте.
2. Для входа в web-интерфейс и авторизации terraform в vault используйте токен "education".
3. Создайте новый секрет по пути http://127.0.0.1:8200/ui/vault/secrets/secret/create
Path: example  
secret data key: test 
secret data value: congrats!  
4. Считайте этот секрет с помощью terraform и выведите его в output по примеру:
```
provider "vault" {
 address = "http://<IP_ADDRESS>:<PORT_NUMBER>"
 skip_tls_verify = true
 token = "education"
}
data "vault_generic_secret" "vault_example"{
 path = "secret/example"
}

output "vault_example" {
 value = "${nonsensitive(data.vault_generic_secret.vault_example.data)}"
} 

Можно обратиться не к словарю, а конкретному ключу:
terraform console: >nonsensitive(data.vault_generic_secret.vault_example.data.<имя ключа в секрете>)
```
5. Попробуйте самостоятельно разобраться в документации и записать новый секрет в vault с помощью terraform. 


<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создадим отдельный каталог ***./vault***.  
2) В нём создаём файл ***docker-compose.yml*** для разворачиания VAULT в конйтенере.     
2) Создаём файл ***vault.tf***. Опаисываем в нём описания параметров провайдера, чтения/вывода, записи секрета.  
3) создём контейнер ***docker compose up -d***.  
4) Заходим в браузере по адресу ***http://127.0.0.1:8200/ui*** с токеном ***education***.  
5) Создадим секрет ***test:congrats!***.  
6) Из каталога ***./vault*** запускаем ***terraform init***, ***terraform plan***, ***terraform apply***. 
7) Cекрет извлечён из Vault и выведен в output. 
 

Файлы.    
<a href="./vault.docker-compose.yml" target="_blank"> ./vault/docker-compose.yml </a>  
<a href="./vault.vault.tf" target="_blank"> ./vault/vault.tf </a>  



Скриншоты.  

![Задание 7. Скриншот 1](screenshots/scr7_1.png)  
![Задание 7. Скриншот 2](screenshots/scr7_2.png)  
![Задание 7. Скриншот 3](screenshots/scr7_3.png)  
![Задание 7. Скриншот 4](screenshots/scr7_4.png)  
![Задание 7. Скриншот 5](screenshots/scr7_5.png)  
![Задание 7. Скриншот 6](screenshots/scr7_6.png)  

------

### Задание 8*
Попробуйте самостоятельно разобраться в документаци и с помощью terraform remote state разделить root модуль на два отдельных root-модуля: создание VPC , создание ВМ . 

### Правила приёма работы

В своём git-репозитории создайте новую ветку terraform-04, закоммитьте в эту ветку свой финальный код проекта. Ответы на задания и необходимые скриншоты оформите в md-файле в ветке terraform-04.

В качестве результата прикрепите ссылку на ветку terraform-04 в вашем репозитории.

**Важно.** Удалите все созданные ресурсы.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) В корневом каталоге создаём подкаталоги ***./env/vpc*** и ***./env/vm***. В ***vpc*** создаём файлы ***main.tf***, ***variables.tf***, ***outputs.tf***, ***providers.tf***, ***terraform.tfvars***. В каталоге ***vm*** - ***main.tf***, ***variables.tf***, ***terraform.tfvars***.    
2) Один state будет отвечать за сеть, второй — за вычислительные ресурсы, а связь между ними будет через ***outputs***.  
3) В root‑модуле VPC вызываем наш модуль ***modules/vpc*** и публикуем нужные ***outputs***: ***subnet_id*** и ***security_group_id***, чтобы второй root‑модуль мог их использовать.  
4) Во втором root‑модуле подключаем state первого через ***terraform_remote_state***. Если state локальный, можно использовать ***backend local*** и указать путь к ***terraform.tfstate*** первого root‑модуля. VM больше не создаёт сеть сам и не знает как она устроена. Он просто берёт готовые output из state VPC.  
5) Запускаем по очереди ***cd ./env/vpc*** ***terraform init*** ***terraform apply***
6) Потом ***cd ./env/vm*** ***terraform init*** ***terraform apply***.  
7) Ресурсы созданы.  



Файлы ***./env/vpc***:    
<a href="./env/vpc/main.tf" target="_blank"> ./env/vpc/main.tf </a>  
<a href="./env/vpc/variables.tf" target="_blank"> ./env/vpc/variables.tf </a>  
<a href="./env/vpc/outputs.tf" target="_blank"> ./env/vpc/outputs.tf </a>  

Файлы ***./env/vm***:    
<a href="./env/vm/main.tf" target="_blank"> ./env/vm/main.tf </a>  
<a href="./env/vm/variables.tf" target="_blank"> ./env/vm/variables.tf </a>  


Скриншоты.  

![Задание 8. Скриншот 1](screenshots/scr8_1.png)  
![Задание 8. Скриншот 2](screenshots/scr8_2.png)  
![Задание 8. Скриншот 3](screenshots/scr8_3.png)  
![Задание 8. Скриншот 4](screenshots/scr8_4.png)  
![Задание 8. Скриншот 5](screenshots/scr8_5.png)  


