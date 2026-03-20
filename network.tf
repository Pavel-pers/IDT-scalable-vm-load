resource "yandex_vpc_network" "origin" {
  name = "idt-network"
}

resource "yandex_vpc_subnet" "subnet1" {
  name           = "idt-subnet-A"
  zone           = var.zone
  network_id     = yandex_vpc_network.origin.id
  v4_cidr_blocks = ["10.1.0.0/24"]
}

