resource "yandex_iam_service_account" "instance_group_user" {
  name        = "idt-instance-group"
}

resource "yandex_resourcemanager_folder_iam_member" "ig_compute_member" {
  folder_id = var.folder_id
  role      = "compute.editor"
  member    = "serviceAccount:${yandex_iam_service_account.instance_group_user.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "ig_alb_member" {
  folder_id = var.folder_id
  role      = "alb.editor"
  member    = "serviceAccount:${yandex_iam_service_account.instance_group_user.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "ig_monitoring_member" {
  folder_id = var.folder_id
  role      = "monitoring.viewer"
  member    = "serviceAccount:${yandex_iam_service_account.instance_group_user.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "ig_vpc" {
  folder_id = var.folder_id
  role      = "vpc.user"
  member    = "serviceAccount:${yandex_iam_service_account.instance_group_user.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "ig_vpc_public" {
  folder_id = var.folder_id
  role      = "vpc.publicAdmin"
  member    = "serviceAccount:${yandex_iam_service_account.instance_group_user.id}"
}