resource "yandex_alb_backend_group" "main" {
  name = "main-backend-group"

  # Backend 1: статичные VM
  http_backend {
    name             = "static-backend"
    weight           = 1
    port             = 80
    target_group_ids = [yandex_alb_target_group.static_target_group.id]


    healthcheck {
      timeout             = "2s"
      interval            = "5s"
      healthy_threshold   = 2
      unhealthy_threshold = 2
      http_healthcheck {
        path = "/"
      }
    }
  }

  http_backend {
    name   = "autoscaled-backend"
    weight = 1
    port   = 80
    target_group_ids = [
      yandex_compute_instance_group.autoscaled-group.application_load_balancer[0].target_group_id
    ]

    healthcheck {
      timeout             = "2s"
      interval            = "5s"
      healthy_threshold   = 2
      unhealthy_threshold = 2
      http_healthcheck {
        path = "/"
      }
    }
  }
}

resource "yandex_alb_http_router" "main" {
  name = "main-http-router"
}

resource "yandex_alb_virtual_host" "main" {
  name           = "main-vhost"
  http_router_id = yandex_alb_http_router.main.id

  route {
    name = "default-route"
    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.main.id
      }
    }
  }
}

resource "yandex_alb_load_balancer" "main" {
  name       = "main-alb"
  network_id = yandex_vpc_network.origin.id

  allocation_policy {
    location {
      zone_id   = var.zone
      subnet_id = yandex_vpc_subnet.subnet1.id
    }
  }

  listener {
    name = "http-listener"

    endpoint {
      address {
        external_ipv4_address {}
      }
      ports = [80]
    }

    http {
      handler {
        http_router_id = yandex_alb_http_router.main.id
      }
    }
  }
}