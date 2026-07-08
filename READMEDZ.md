# Домашнее задание к занятию «Использование Terraform в команде»

### Цели задания

1. Научиться использовать remote state с блокировками.
2. Освоить приёмы командной работы.


### Чек-лист готовности к домашнему заданию

1. Зарегистрирован аккаунт в Yandex Cloud. Использован промокод на грант.
2. Установлен инструмент Yandex CLI.
3. Любые ВМ, использованные при выполнении задания, должны быть прерываемыми, для экономии средств.

------
### Внимание!! Обязательно предоставляем на проверку получившийся код в виде ссылки на ваш github-репозиторий!
Убедитесь что ваша версия **Terraform** ~>1.12.0
Пишем красивый код, хардкод значения не допустимы!

------
### Задание 0
1. Прочтите статью: https://neprivet.com/
2. Пожалуйста, распространите данную идею в своем коллективе.

------

### Задание 1

1. Возьмите код:
- из [ДЗ к лекции 4](https://github.com/netology-code/ter-homeworks/tree/main/04/src),
- из [демо к лекции 4](https://github.com/netology-code/ter-homeworks/tree/main/04/demonstration1).
2. Проверьте код с помощью tflint и checkov. Вам не нужно инициализировать этот проект.
3. Перечислите, какие **типы** ошибок обнаружены в проекте (без дублей).

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Копирем в проект в папку zadanie1 код из   [ДЗ к лекции 4](https://github.com/netology-code/ter-homeworks/tree/main/04/src) и [демо к лекции 4](https://github.com/netology-code/ter-homeworks/tree/main/04/demonstration1).    
![Задание 1. Tree](screenshots/scr_tree.png)  

2) Применим к каталогам ***src*** и ***demo1*** команду ***tflint --recursive*** рекурсивно из подкаталога ***zadanie1***. Так ***tflint*** обойдёт все подкаталоги и проанализирует файлы *** .tf***.      
3) Получаем 10 ошибок. Вот типы:  
   -отсутствуют ограничения версий провайдеров в блоке ***required_providers (random, template, yandex)*** – правило ***terraform_required_providers***.   
   -источник модуля из Git не закреплён на конкретной версии и использует ветку main – правило ***terraform_module_pinned_source***.  
   -объявлены, но не используются входные переменные ***public_key***, ***vms_ssh_root_key***, ***vm_web_name***, ***vm_db_name*** – правило ***terraform_unused_declarations***.  
4) Сделаем то же самое только при помощи команды ***checkov -d .*** из подкаталога ***zadanie1***.  
5) Checkov обнаружил:  
   -источник Terraform-модуля не закреплён на конкретном ***commit hash (CKV_TF_1)***.  
   -источник Terraform-модуля не закреплён на ***tag*** с номером версии ***(CKV_TF_2)***.  
   Ошибки относятся к строкам, где модуль подключается через Git. Если подключаем модуль из Git, то нельзя указывать просто ветку, нужно явно указать конкретный ***commit hash***.   

Скриншоты.  

![Задание 1. Скриншот 1](screenshots/scr1_1.png)  
![Задание 1. Скриншот 2](screenshots/scr1_2.png)  
![Задание 1. Скриншот 3](screenshots/scr1_3.png)  
![Задание 1. Скриншот 4](screenshots/scr1_4.png)  


------

### Задание 2

1. Возьмите ваш GitHub-репозиторий с **выполненным ДЗ 4** в ветке 'terraform-04' и сделайте из него ветку 'terraform-05'.
2. Настройте remote state с встроенными блокировками:
   - Создайте S3 bucket в Yandex Cloud для хранения state (если еще не создан)
   - Создайте service account с правами на чтение/запись в bucket
   - Настройте backend в providers.tf с использованием нового механизма блокировок:
     ```hcl
     terraform {
       required_version = "~>1.12.0"
       
       backend "s3" {
         bucket  = "ваш-bucket-name"
         key     = "terraform.tfstate"
         region  = "ru-central1"
         
         # Встроенный механизм блокировок (Terraform >= 1.6)
         # Не требует отдельной базы данных!
         use_lockfile = true
         
         endpoints = {
           s3 = "https://storage.yandexcloud.net"
         }
         
         skip_region_validation      = true
         skip_credentials_validation = true
         skip_requesting_account_id  = true
         skip_s3_checksum            = true
       }
     }
     ```
   - Выполните `terraform init -migrate-state` для миграции state в S3
   - Предоставьте скриншоты процесса настройки и миграции
3. Закоммитьте в ветку 'terraform-05' все изменения.
4. Откройте в проекте terraform console, а в другом окне из этой же директории попробуйте запустить terraform apply.
5. Пришлите ответ об ошибке доступа к state (блокировка должна сработать автоматически).
6. Принудительно разблокируйте state командой `terraform force-unlock <LOCK_ID>`. Пришлите команду и вывод.

**Примечание:** В Terraform >= 1.6 появился встроенный механизм блокировок через `use_lockfile = true`. 
Это упрощает настройку - больше не нужно создавать отдельную базу данных (YDB в режиме DynamoDB) для хранения блокировок.
Lock-файл создается автоматически в том же S3 bucket рядом с state-файлом с именем `<key>.lock.info`.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Копирем локально проект из предыдущего задания репо ***terraform4***, ветки ***terraform-04*** в проект ***terraform5***, ветку ***terraform-05***, подкаталог ***zadanie2***.  
2) Далее работаем из каталога ***./terraform5/zadanie2***. Там лежит локальный state. Бакет и сервисный аккаунт уже созданы в YC.  
3) Описываем в файле ***providers.tf*** блок ***backend***.  Так как как ***backend*** создаётся на этапе ***terraform init*** то он не видит статитческие ключи в ***terraform.tfvars***.  
4) Экспортируем ключи в локальные перменные. ***S3 backend*** официально поддерживает эти переменные как способ аутентификации:  
    export AWS_ACCESS_KEY_ID="XXXXXXX"  
    export AWS_SECRET_ACCESS_KEY="XXXXXX"  
5) Запускаем ***terraform init -migrate-state*** из этого же терминала. Видим, что файл ***terraform.tfstate*** перенесён в бакет.   
6) Запускаем в том же терминале ***terraform console*** а в другом окне  -  ***terraform apply***.    
7) Получаем ошибку. Наличие ***backend*** не даёт провайдеру ***aws*** использовать переменные из ***terraform.tfvars*** поэтому ошибка ***Error: failed to refresh cached credentials***.  
8) Закомментируем блок создания бакета в ***main.tf*** и провайдер ***aws*** в ***providers.tf***. Сделам экспорт ключей во второй терминал.  Перезапускаем ***terraform apply***.  Видим ошибку блокировки ***state***. ***backend S3*** с ***use_lockfile = true*** пытается записать ***lock‑файл*** и видит уже существующийи получает ***PreconditionFailed***. Сообщает где хранится ***state*** и предотвращает параллельную запись.  
9) Снимаем блокировку принудительно используюя ID из ошибки ***terraform force-unlock 31c8941b-acda-561a-aefb-eddcfc26a0d5*** с подтверждением.  


Файлы root.    
<a href="./zadanie2/providers.tf" target="_blank"> ./zadanie2/providers.tf </a>  



Скриншоты.  

![Задание 2. Скриншот 1](screenshots/scr2_1.png)  
![Задание 2. Скриншот 2](screenshots/scr2_2.png)  
![Задание 2. Скриншот 3](screenshots/scr2_3.png)  
![Задание 2. Скриншот 4](screenshots/scr2_4.png)  
![Задание 2. Скриншот 5](screenshots/scr2_5.png)  



------
### Задание 3  

1. Сделайте в GitHub из ветки 'terraform-05' новую ветку 'terraform-hotfix'.
2. Проверье код с помощью tflint и checkov, исправьте все предупреждения и ошибки в 'terraform-hotfix', сделайте коммит.
3. Откройте новый pull request 'terraform-hotfix' --> 'terraform-05'. 
4. Вставьте в комментарий PR результат анализа tflint и checkov, план изменений инфраструктуры из вывода команды terraform plan.
5. Пришлите ссылку на PR для ревью. Вливать код в 'terraform-05' не нужно.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создадим локально ветку ***terraform-hotfix***, переключимся на неё, и запушим в ***github.com*** ветку.  
2) Запустим из корневого каталога проекта рекурсивно ***tfliny --recursive***. Удивимся количеству ошибок (37!) и попробуем исправить. 
3) Добавим ***required_version*** в каждый ***terraform {}*** блок, где его нет.  
4) Заменим в ссылках  на гитхаб ***ref=main*** на конкретный  фиксированный тег ***ref=1.0.0 ***.  
5) Добавим номера версий провайдеров. Например  ***version = "~> 2.2"*** в объявление ***template***.  
6) Неиспользуемые входные переменые ....
7) В общем в ходе выполнения заданиЯ часть кода была закомментирована и теперь "зависли" переменные. Всё исправл.  Ошибок ноль.
8) Теперь запустим команду ***cheсkov -d .***.  Команда нашла ошибки. Часть исправим, а ещё часть пропустим. ***сheckov*** поддерживает inline‑пропуски через комментарий формата ***checkov:skip=<check_id>:<reason>***.    
9) Запускаем ***terraform init***. Получаем ошибку бэкенда. Комментируем бэкенд S3. Запускаем ***terraform init -reconfigure***. Ok 
10) Запускаем ***terraform plan***. Получаем снова ошибку бэкенда. 
11) Удаляем каталог ***.terraform*** и ***.terraform.lock.hcl***.  
12) Включим локальный бэкенд ***backend "local" {}*** и переинициализируемся ***terraform init -migrate-state***.  
13) Запускаем ***terraform plan***. Terraform выводит предупреждения о значениях для переменных из общего ***terraform.tfvars***, которые в zadanie2 не объявлены. Конфигурация при этом согласована со state, изменений нет.  
14) Пушим проект в гитхаб и делаем запрос на изменение с комментарием.   


Файлы root.    
<a href="./zadanie2/terraform-plan.txt" target="_blank"> ./zadaine2/terraform-plan.txt </a>  

Ссылка на PR:  
[https://github.com/x-optima/terraform5/pull/1](https://github.com/x-optima/terraform5/pull/1) 

Скриншоты.  

![Задание 3. Скриншот 1](screenshots/scr3_1.png)  
![Задание 3. Скриншот 2](screenshots/scr3_2.png)  
![Задание 3. Скриншот 3](screenshots/scr3_3.png)  
![Задание 3. Скриншот 4](screenshots/scr3_4.png)  
![Задание 3. Скриншот 5](screenshots/scr3_5.png)  
![Задание 3. Скриншот 6](screenshots/scr3_6.png)  
![Задание 3. Скриншот 7](screenshots/scr3_7.png)  
![Задание 3. Скриншот 8](screenshots/scr3_8.png)  
![Задание 3. Скриншот 9](screenshots/scr3_9.png)  
![Задание 3. Скриншот 10](screenshots/scr3_10.png)  
![Задание 3. Скриншот 11](screenshots/scr3_11.png)  
![Задание 3. Скриншот 12](screenshots/scr3_12.png)  
![Задание 3. Скриншот 13](screenshots/scr3_13.png)  



------
### Задание 4

1. Напишите переменные с валидацией и протестируйте их, заполнив default верными и неверными значениями. Предоставьте скриншоты проверок из terraform console. 

- type=string, description="ip-адрес" — проверка, что значение переменной содержит верный IP-адрес с помощью функций cidrhost() или regex(). Тесты:  "192.168.0.1" и "1920.1680.0.1";
- type=list(string), description="список ip-адресов" — проверка, что все адреса верны. Тесты:  ["192.168.0.1", "1.1.1.1", "127.0.0.1"] и ["192.168.0.1", "1.1.1.1", "1270.0.0.1"].


<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создаём каталог ***zadanie4*** и файл ***variables.tf***.  
2) В файле описываем переменные с блоками ***validate***.  
   ***ip_address*** типа ***string*** - проверка, что значение похоже на валидный IPv4.  
   ***ip_addresses*** типа ***list(string)*** - проверка, что каждый элемент списка — валидный IPv4.
   Присваиваем сначала правильные значения в ***defaut***  и убедимся, что ***terraform init/validate*** проходят.    
3) Для ***variable "ip_address" type = string*** блок ***validate*** содержат ***regex(...)***, которое пытается сопоставить строку с шаблоном IPv4 и ***can(....)***, которая защищает от ошибок, если строка вообще не подходит. Тогда условие даёт ***false***.  
4) Для списка ***variable "ip_addresses" type = list(string)*** цикл ***for ip in var.ip_addresses*** прогоняет каждый адрес через ту же проверку.***alltrue([...])*** возвращает ***true*** только если все элементы внутри ***true***. Если все адреса валидны, то процедура валидации проходит. Если хоть один адрес неверный, то весь ***alltrue*** даёт ***false***.    
4) Запускам ***terraform init***, ***terraform console***.  
5) В консоли проверяем корректный одиночный IP при помощи выражения ***can(regex("^(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$","192.168.0.1"))***. Получаем ответ ***true***.    
6) Некорретный IP при помощи выражения ***can(regex("^(25[0-5]|2[0-4][0-9]|[1]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[1]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[1]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[1]?[0-9][0-9]?)$","1920.1680.0.1"))***. Получаем ответ ***false***.     
7) Проверяем корректный список IP при помощи того же regex, только применяем его ко всем элементам списка через ***for*** и ***alltrue***.  
```
alltrue([
  for ip in ["192.168.0.1", "1.1.1.1", "127.0.0.1"] :
  can(regex("^(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$", ip))
])
```
```
alltrue([
  for ip in ["192.168.0.1", "1.1.1.1", "1270.0.0.1"] :
  can(regex("^(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$", ip))
])
```

Файл.    
<a href="./zadanie4/variables.tf" target="_blank"> ./zadanie4/variables.tf </a>  



Скриншоты.  

![Задание 4. Скриншот 1](screenshots/scr4_1.png)  
![Задание 4. Скриншот 2](screenshots/scr4_2.png)  



## Дополнительные задания (со звёздочкой*)

**Настоятельно рекомендуем выполнять все задания со звёздочкой.** Их выполнение поможет глубже разобраться в материале.   
Задания со звёздочкой дополнительные, не обязательные к выполнению и никак не повлияют на получение вами зачёта по этому домашнему заданию. 
------
### Задание 5*
1. Напишите переменные с валидацией:
- type=string, description="любая строка" — проверка, что строка не содержит символов верхнего регистра;
- type=object — проверка, что одно из значений равно true, а второе false, т. е. не допускается false false и true true:
```
variable "in_the_end_there_can_be_only_one" {
    description="Who is better Connor or Duncan?"
    type = object({
        Dunkan = optional(bool)
        Connor = optional(bool)
    })

    default = {
        Dunkan = true
        Connor = false
    }

    validation {
        error_message = "There can be only one MacLeod"
        condition = <проверка>
    }
}
```
<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Создаём каталог ***zadanie5*** и файл ***variables.tf***.  
2) В файле описываем переменную-строку без заглавных букв ***variable "any_string"*** c блоком ***validate***.
Выражение ***^[^A-Z]*$*** - шаблон «строка из нуля или более символов, ни один из которых не в диапазоне A–Z», т.е. без заглавных.
***can(regex(...))*** даёт ***true***, если строка подходит под шаблон, и ***false***, если нет.  
3) Проверяем:
```  
can(regex("^[^A-Z]*$", "lowercase only"))
```
```
can(regex("^[^A-Z]*$", "lowercase only"))
```
4) Объявляем переменную ***variable "in_the_end_there_can_be_only_one"*** и блок ***condition***.   
```
  condition = (
      var.in_the_end_there_can_be_only_one.Dunkan !=
      var.in_the_end_there_can_be_only_one.Connor
    )
```
Если ***Dunkan = true***, ***Connor = false***, тогда значения разные и условие даёт ***true***.  
Если ***Dunkan = false***, ***Connor = true***, тогда тоже разные. Результат  - ***true***.  
Недопустимый вариант. Если оба ***true*** или оба ***false***, тогда результат  - ***false*** и выводится сообщение об ошибке.
5) В консоли протестируем только условие.   

Файл.    
<a href="./zadanie5/variables.tf" target="_blank"> ./zadanie5/variables.tf </a>  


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

1. Настройте любую известную вам CI/CD-систему. Если вы ещё не знакомы с CI/CD-системами, настоятельно рекомендуем вернуться к этому заданию после изучения Jenkins/Teamcity/Gitlab.
2. Скачайте с её помощью ваш репозиторий с кодом и инициализируйте инфраструктуру.
3. Уничтожьте инфраструктуру тем же способом.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) Будем разворачивать собственный GitLab-контур CI/CD в Yandex Cloud, который сможет выполнять Terraform‑команды для создания и удаления инфраструктуры.  
Всё будет завязано на три слоя: Terraform → Ansible → GitLab CI.      
2) Создаём каталог ***zadanie6*** и в нём будет проект.  
3) Файлы:  
***providers.tf*** подключает провайдер ***yandex-cloud/yandex*** и ***hashicorp/local***, настраивает провайдер ***Yandex*** (cloud_id, folder_id, зона, ключ сервисного аккаунта).  
***variables.tf*** и ***terraform.tfvars*** описывают входные параметры: идентификаторы облака/каталога, путь к ключу, SSH‑ключ и суффикс ***flow*** для имен ресурсов.  
***network.tf*** создаёт VPC‑сеть ***develop***, ***NAT‑шлюз***, таблицу маршрутов и две подсети (***develop_a***, ***develop_b***) плюс ***security groups***:  
***gitlabserver-sg*** описывает доступ извне к GitLab server (SSH 22, HTTP 80, HTTPS 443);  
***LAN-sg*** разрешает внутренний трафик по 10.0.0.0/8.  
***main.tf*** создаёт две виртуальные машины: ***yandex_compute_instance.gitlabserver*** — сервер GitLab и ***yandex_compute_instance.gitlabrunner*** — хост для GitLab Runner.  

Обе ВМ получают ***cloud-init*** через шаблон ***cloud_init.tpl***, который создаёт пользователя ***yc-user*** с SSH‑ключом.  
В конце ***main.tf*** ресурс ***local_file.inventory*** генерирует ***hosts.ini*** с IP‑адресами ВМ и общими Ansible‑переменными.  
После ***terraform apply*** у нас есть сеть, две ВМ, пользователь yc-user и файл инвентаря для Ansible ***hosts.ini***.  

4) При помощи Ansible превращаем ВМ в GitLab + Runner.  
Файлы Ansible находятся в каталоге ***/zadanie6/ansible***.    
***gitlab.yml*** — плейбук, который подключается к группе серверов ***gitlab_servers*** из ***hosts.ini*** и устанавливает GitLab CE. Он ставит зависимости, добавляет репозиторий и через пакет gitlab-ce поднимает инстанс.  
***EXTERNAL_URL*** задаём так, чтобы GitLab был доступен по IP сервера.  
***runner.yml*** — плейбук для группы ***gitlab_runners***. Он ставит Docker и зависимости,создаёт каталог ***/srv/gitlab-runner/config***, проверяет наличие ***config.toml***, чтобы не регистрировать ***runner*** повторно, запускает одноразовый контейнер ***gitlab/gitlab-runner*** с командой ***register --non-interactive***, для привязки ***runner*** к GitLab‑серверу по URL и ***registration token*** (из vars.yml), поднимает постоянный контейнер ***gitlab/gitlab-runner***, который затем выполняет ***pipeline job’ы GitLab*** через ***Docker executor***.  
***vars.yml*** хранит переменную ***gitlab_runner_registration_token***, которую нужно будет заполнить после того, как возьмём токен в GitLab для runner.  
Таким образом, Ansible настраивает чистые ВМ до рабочей пары ***GitLab server*** + зарегистрированный ***GitLab Runner***.  

5) Когда ***GitLab*** и ***Runner*** готовы, понадобится файл ***.gitlab-ci.yml***. Он описан в каталоге ***zadanie6***.  
Задаёт ***Docker‑image***, в котором будут выполняться все job’ы;  
Описывает стадии развёртывания инфраструктуры: ***init***, ***validate***, ***plan***, ***apply***, ***destroy***;  
Команды Terraform в ***.gitlab-ci.yml*** выполняются из корня репозитория. Для корректной работы в этом каталоге должны находиться Terraform‑файлы корневого модуля ***(*.tf)***, либо должен быть явно указан путь к подкаталогу с конфигурацией.    
Cтадии:  
***init***        - ***terraform init*** инициализирует backend и провайдеры;  
***validate***    - ***terraform validate*** проверяет конфиг;  
***plan***        - ***terraform plan*** строит план изменений;  
***apply*** (обычно вручную) - применяет план ***terraform apply -auto-approve***;  
***destroy*** (тоже ручной) - удаляет всю инфраструктуру ***terraform destroy -auto-approve***.  

***GitLab Runner*** получает ***pipeline-job*** от ***GitLab***, запускает контейнер с Terraform‑образом и выполняет Terraform‑команды для управления инфраструктурой в Yandex Cloud.  
Данная CI/CD‑система может скачать репозиторий с кодом через GitLab и инициализировать инфраструктуру Terraform (***init/plan/apply***).  
Та же система может уничтожить инфраструктуру (***destroy***).  

6) Для запуска/остановки проекта в каталоге ***zadanie6*** есть два bash-скрипта ***deploy.sh*** и ***destroy.sh***.  

***deploy.sh*** -проверяет наличие ***terraform*** и ***ansible-playbook***, выполняет ***terraform fmt/validate/init/plan/apply***, ждёт появления ***hosts.ini***,запускает ***ansible/gitlab.yml***, даёт паузу, чтобы получить ***runner token*** в ***GitLab*** (***Project -> Settings -> CI/CD -> Runners***) и вставить его в ***ansible/vars.yml***, запускает ***ansible/runner.yml*** для регистрации раннера.  

***destroy.sh*** нужен для удаления инфраструктуры через ***terraform destroy***.  
7) В стадии ***apply*** наблюдаются ошибки, потому что в рабочем каталоге ***GitLab job*** отсутствуют Terraform‑файлы ***(*.tf)***. Поэтому ***terraform init*** выполняется в пустой директории, а ***terraform apply*** завершается ошибкой ***No configuration files***.  

Файлы zadanie6:  
<a href="./zadanie6/.gitlab-ci.yml" target="_blank"> .gitlab-ci.yml </a>  
<a href="./zadanie6/main.tf" target="_blank"> main.tf </a>  
<a href="./zadanie6/network.tf" target="_blank"> network.tf </a>  
<a href="./zadanie6/providers.tf" target="_blank"> providers.tf </a>  
<a href="./zadanie6/variables.tf" target="_blank"> variables.tf </a>  
<a href="./zadanie6/cloud_init.tpl" target="_blank"> cloud_init.tpl </a>  
<a href="./zadanie6/deploy.sh" target="_blank"> deploy.sh </a>  
<a href="./zadanie6/destroy.sh" target="_blank"> destroy.sh </a>  
<a href="./zadanie6/ansible/gitlab.yml" target="_blank"> /ansible/gitlab.yml </a>  
<a href="./zadanie6/ansible/runner.yml" target="_blank"> /ansible/runner.yml </a>  
<a href="./zadanie6/ansible/vars.yml" target="_blank"> /ansible/vars.yml </a>  


Скриншоты.  

![Задание 6. Скриншот 1](screenshots/scr6_1.png)  
![Задание 6. Скриншот 2](screenshots/scr6_2.png)  
![Задание 6. Скриншот 3](screenshots/scr6_3.png)  
![Задание 6. Скриншот 4](screenshots/scr6_4.png)  
![Задание 6. Скриншот 5](screenshots/scr6_5.png)  
![Задание 6. Скриншот 6](screenshots/scr6_6.png)  
![Задание 6. Скриншот 7](screenshots/scr6_7.png)  
![Задание 6. Скриншот 8](screenshots/scr6_8.png)  
![Задание 6. Скриншот 9](screenshots/scr6_9.png)  
![Задание 6. Скриншот 10](screenshots/scr6_10.png)  
![Задание 6. Скриншот 11](screenshots/scr6_11png)  
![Задание 6. Скриншот 12](screenshots/scr6_12.png)  



------
### Задание 7*
1. Настройте отдельный terraform root модуль, который будет создавать инфраструктуру для remote state:
   - S3 bucket для tfstate с версионированием
   - Сервисный аккаунт с необходимыми правами (storage.editor)
   - Static access key для сервисного аккаунта
2. Output должен содержать:
   - Имя bucket
   - Access key ID и Secret key (sensitive)
   - Пример конфигурации backend для использования
3. После создания инфраструктуры используйте outputs для настройки backend в основном проекте.

**Примечание:** Так как используется `use_lockfile = true`, создавать YDB/DynamoDB больше не требуется.
Блокировки реализованы встроенным механизмом Terraform и хранятся в том же S3 bucket. 

### Правила приёма работы

Ответы на задания и необходимые скриншоты оформите в md-файле в ветке terraform-05.

В качестве результата прикрепите ссылку на ветку terraform-05 в вашем репозитории.

**Важно.** Удалите все созданные ресурсы.

<span style="color:red"> 

## Ответ  
<span style="color:black">


1) 

Файлы root.    
<a href="providers.tf" target="_blank"> providers.tf </a>  
<a href="main.tf" target="_blank"> main.tf </a>  


Скриншоты.  

![Задание 7. Скриншот 1](screenshots/scr7_1.png)  
![Задание 7. Скриншот 2](screenshots/scr7_2.png)  
![Задание 7. Скриншот 3](screenshots/scr7_3.png)  
![Задание 7. Скриншот 4](screenshots/scr7_4.png)  
![Задание 7. Скриншот 5](screenshots/scr7_5.png)  
![Задание 7. Скриншот 6](screenshots/scr7_6.png)  
![Задание 7. Скриншот 7](screenshots/scr7_7.png)  
![Задание 7. Скриншот 8](screenshots/scr7_8.png)  


