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
14) 


Файлы root.    
<a href="./zadanie2/terraform-plan.txt" target="_blank"> ./zadaine2/terraform-plan.txt </a>  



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


1) 

Файлы root.    
<a href="providers.tf" target="_blank"> providers.tf </a>  
<a href="main.tf" target="_blank"> main.tf </a>  


Скриншоты.  

![Задание 4. Скриншот 1](screenshots/scr4_1.png)  
![Задание 4. Скриншот 2](screenshots/scr4_2.png)  
![Задание 4. Скриншот 3](screenshots/scr4_3.png)  
![Задание 4. Скриншот 4](screenshots/scr4_4.png)  
![Задание 4. Скриншот 5](screenshots/scr4_5.png)  
![Задание 4. Скриншот 6](screenshots/scr4_6.png)  
![Задание 4. Скриншот 7](screenshots/scr4_7.png)  
![Задание 4. Скриншот 8](screenshots/scr4_8.png)  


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


1) 

Файлы root.    
<a href="providers.tf" target="_blank"> providers.tf </a>  
<a href="main.tf" target="_blank"> main.tf </a>  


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


1) 

Файлы root.    
<a href="providers.tf" target="_blank"> providers.tf </a>  
<a href="main.tf" target="_blank"> main.tf </a>  


Скриншоты.  

![Задание 6. Скриншот 1](screenshots/scr6_1.png)  
![Задание 6. Скриншот 2](screenshots/scr6_2.png)  
![Задание 6. Скриншот 3](screenshots/scr6_3.png)  
![Задание 6. Скриншот 4](screenshots/scr6_4.png)  
![Задание 6. Скриншот 5](screenshots/scr6_5.png)  
![Задание 6. Скриншот 6](screenshots/scr6_6.png)  
![Задание 6. Скриншот 7](screenshots/scr6_7.png)  
![Задание 6. Скриншот 8](screenshots/scr6_8.png)  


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


