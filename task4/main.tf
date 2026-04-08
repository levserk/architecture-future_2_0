# ==============================================================================
# Облачная инфраструктура «Будущее 2.0»
# Yandex Cloud — IaaS + Terraform
# ==============================================================================

terraform {
  required_version = ">= 1.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.95"
    }
  }
}

provider "yandex" {
  token     = var.yc_token
  cloud_id  = var.yc_cloud_id
  folder_id = var.yc_folder_id
  zone      = var.yc_zone
}

# ==============================================================================
# Сеть (VPC)
# ==============================================================================

resource "yandex_vpc_network" "main" {
  name        = var.network_name
  description = "VPC для платформы данных «Будущее 2.0»"
}

# ── Подсети по доменам ───────────────────────────────────────────────────────

resource "yandex_vpc_subnet" "domain" {
  for_each = var.subnets

  name           = "${var.network_name}-${each.key}"
  description    = "Подсеть домена ${each.key}"
  network_id     = yandex_vpc_network.main.id
  zone           = each.value.zone
  v4_cidr_blocks = each.value.cidr
}

# ==============================================================================
# Виртуальные машины
# ==============================================================================

resource "yandex_compute_instance" "vm" {
  for_each = var.vm_configs

  name        = "vm-${each.key}"
  hostname    = each.key
  description = each.value.description
  zone        = var.subnets[each.value.subnet_key].zone

  platform_id = "standard-v3"

  resources {
    cores         = each.value.cores
    memory        = each.value.memory
    core_fraction = each.value.core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = var.vm_image_id
      size     = each.value.disk_size
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.domain[each.value.subnet_key].id
    nat       = each.key == "bastion" ? true : false
  }

  metadata = {
    user-data = <<-EOF
      #cloud-config
      users:
        - name: ${var.vm_user}
          groups: sudo
          shell: /bin/bash
          sudo: 'ALL=(ALL) NOPASSWD:ALL'
          ssh_authorized_keys:
            - ${file(var.ssh_public_key_path)}
    EOF
  }

  scheduling_policy {
    preemptible = true
  }

  allow_stopping_for_update = true
}
