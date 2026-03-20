resource "yandex_compute_instance_group" "autoscaled-group" {
  name               = "idt-autoscaled-ig"
  folder_id          = var.folder_id
  service_account_id = yandex_iam_service_account.instance_group_user.id

  instance_template {
    platform_id = "standard-v3"

    resources {
      cores         = 2
      memory        = 1
      core_fraction = 20
    }

    boot_disk {
      mode = "READ_WRITE"
      initialize_params {
        image_id = "fd8rnq92aj5v7sgi91e8"
        size     = 10
        type     = "network-hdd"
      }
    }

    network_interface {
      network_id = yandex_vpc_network.origin.id
      subnet_ids = [yandex_vpc_subnet.subnet1.id]
      nat        = true
    }

    scheduling_policy {
      preemptible = true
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

  scale_policy {
    auto_scale {
      auto_scale_type        = "REGIONAL"
      initial_size           = 1
      max_size               = 3
      min_zone_size          = 0
      measurement_duration   = 60
      warmup_duration        = 60
      stabilization_duration = 120

      custom_rule {
        rule_type   = "WORKLOAD"
        metric_type = "GAUGE"
        metric_name = "cpu_usage"
        target      = 60
        service     = "compute"
        folder_id   = var.folder_id
      }
    }
  }

  allocation_policy {
    zones = [var.zone]
  }

  deploy_policy {
    max_unavailable = 1
    max_expansion   = 1
    max_creating    = 3
    max_deleting    = 3
  }

  application_load_balancer {
    target_group_name        = "ig-autoscaled-tg"
    target_group_description = "Target group from Instance Groups"
  }

  depends_on = [
    yandex_resourcemanager_folder_iam_member.ig_compute_member,
    yandex_resourcemanager_folder_iam_member.ig_alb_member,
  ]
}