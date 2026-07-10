#./env/vm/main.tf 

terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      version = "0.213.0"
    }
    template = {
      source  = "hashicorp/template"
      version = "~> 2.2"
    }
  }
  required_version = ">= 1.12.0"
}

provider "yandex" {
  service_account_key_file = file(var.service_account_key_file)
  cloud_id                 = var.cloud_id
  folder_id                = var.folder_id
  zone                     = var.default_zone
}

data "terraform_remote_state" "vpc" {
  backend = "local"

  config = {
    path = "../vpc/terraform.tfstate"
  }
}

data "template_file" "cloudinit" {
  template = file("../../cloud-init.yml")

  vars = {
    ssh_keys = var.ssh_public_key
    vm_user        = var.vm_user
  }
}

module "marketing_vm" {
  source = "../../modules/vm"

  vm_name       = "marketing"
  platform_id   = "standard-v3"
  cores         = 2
  memory        = 2
  core_fraction = 20

  image_family = var.marketing_image_family
  subnet_id    = data.terraform_remote_state.vpc.outputs.subnet_ids["ru-central1-a"]
  nat          = true

  labels = {
    project = "marketing"
  }

  metadata = {
    user-data = data.template_file.cloudinit.rendered
  }
}

module "analytics_vm" {
  source = "../../modules/vm"

  vm_name       = "analytics"
  platform_id   = "standard-v3"
  cores         = 2
  memory        = 2
  core_fraction = 20

  image_family = var.analytics_image_family
  subnet_id    = data.terraform_remote_state.vpc.outputs.subnet_ids["ru-central1-a"]
  nat          = true

  labels = {
    project = "analytics"
  }

  metadata = {
    user-data = data.template_file.cloudinit.rendered
  }
}

