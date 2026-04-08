# ==============================================================================
# Выходные параметры инфраструктуры «Будущее 2.0»
# ==============================================================================

output "network_id" {
  description = "ID VPC-сети"
  value       = yandex_vpc_network.main.id
}

output "subnet_ids" {
  description = "ID подсетей по доменам"
  value = {
    for key, subnet in yandex_vpc_subnet.domain : key => subnet.id
  }
}

output "vm_internal_ips" {
  description = "Внутренние IP-адреса всех VM"
  value = {
    for key, vm in yandex_compute_instance.vm : key => vm.network_interface.0.ip_address
  }
}

output "bastion_public_ip" {
  description = "Публичный IP бастион-хоста (для SSH-доступа)"
  value       = yandex_compute_instance.vm["bastion"].network_interface.0.nat_ip_address
}
