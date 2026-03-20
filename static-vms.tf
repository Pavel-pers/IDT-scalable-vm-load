resource "yandex_compute_instance" "static" {
  count       = 3
  name        = "idt-static-vm-${count.index}"
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores         = 2
    memory        = 1
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = "fd8rnq92aj5v7sgi91e8"
      size     = 10
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.subnet1.id
    nat       = true
  }

  scheduling_policy {
    preemptible = false
  }

  metadata = {
    ssh-keys  = "ubuntu:${var.ssh_pubkey}"
    user-data = <<-EOF
      #cloud-config
      package_update: true
      packages:
        - nginx
      runcmd:
        - systemctl enable nginx
        - systemctl start nginx
    EOF
  }
}

resource "yandex_alb_target_group" "static_target_group" {
  name = "idt-static-target-group"
  description = "Target Group frpm Static"

  target {
    subnet_id  = yandex_vpc_subnet.subnet1.id
    ip_address = yandex_compute_instance.static[0].network_interface[0].ip_address
  }
  target {
    subnet_id  = yandex_vpc_subnet.subnet1.id
    ip_address = yandex_compute_instance.static[1].network_interface[0].ip_address
  }
  target {
    subnet_id  = yandex_vpc_subnet.subnet1.id
    ip_address = yandex_compute_instance.static[2].network_interface[0].ip_address
  }
}