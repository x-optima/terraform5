#locals.tf 

# Рендерим файл cloud-init.yml как шаблон
# Подстановки переменных в шаблон ${vm_user} и ${ssh_keys} будут заменены значениями из блока vars.

#data "template_file" "cloudinit" {

  # Читаем шаблон cloud-init из файла в корне модуля
#  template = file("${path.module}/cloud-init.yml")

  # Подставляем значения переменных Terraform в шаблон.
  # vm_user → имя пользователя, которого создаст cloud-init.
  # ssh_keys → список SSH-ключей в формате JSON, как требует cloud-init.

#  vars = {
#    vm_user  = var.vm_user
#    ssh_keys = jsonencode([var.ssh_public_key])
#  }
#}