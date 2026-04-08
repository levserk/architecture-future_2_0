# ==============================================================================
# Переменные для облачной инфраструктуры «Будущее 2.0»
# ==============================================================================

# ── Yandex Cloud ─────────────────────────────────────────────────────────────

variable "yc_token" {
  description = "OAuth-токен или IAM-токен для Yandex Cloud"
  type        = string
  sensitive   = true
}

variable "yc_cloud_id" {
  description = "ID облака Yandex Cloud"
  type        = string
}

variable "yc_folder_id" {
  description = "ID каталога (folder) Yandex Cloud"
  type        = string
}

variable "yc_zone" {
  description = "Зона доступности по умолчанию"
  type        = string
  default     = "ru-central1-a"
}

# ── Сеть ─────────────────────────────────────────────────────────────────────

variable "network_name" {
  description = "Имя VPC-сети"
  type        = string
  default     = "future20-vpc"
}

variable "subnets" {
  description = "Подсети по доменам: ключ — имя, значение — CIDR и зона"
  type = map(object({
    cidr = list(string)
    zone = string
  }))
  default = {
    # Домен «Клиника» — медицинские системы
    clinic = {
      cidr = ["10.10.1.0/24"]
      zone = "ru-central1-a"
    }
    # Домен «Финтех» — банковские сервисы
    fintech = {
      cidr = ["10.10.2.0/24"]
      zone = "ru-central1-a"
    }
    # Домен «Медицинский ИИ»
    ai = {
      cidr = ["10.10.3.0/24"]
      zone = "ru-central1-b"
    }
    # Data Platform — Lakehouse, Kafka, Airflow, каталог
    data-platform = {
      cidr = ["10.10.4.0/24"]
      zone = "ru-central1-a"
    }
    # Партнёры — onboarding zone (фарма, оборудование)
    partners = {
      cidr = ["10.10.5.0/24"]
      zone = "ru-central1-b"
    }
    # Внутренние операции — HR, инвентарь, бэк-офис
    backoffice = {
      cidr = ["10.10.6.0/24"]
      zone = "ru-central1-a"
    }
    # DMZ — NAT, бастион, внешний доступ
    dmz = {
      cidr = ["10.10.0.0/24"]
      zone = "ru-central1-a"
    }
  }
}

# ── Виртуальные машины ───────────────────────────────────────────────────────

variable "vm_image_id" {
  description = "ID образа ОС (Ubuntu 22.04 LTS)"
  type        = string
  default     = "fd8emvfmfoaordspe1jr" # Ubuntu 22.04 LTS
}

variable "vm_configs" {
  description = "Конфигурации VM по ролям"
  type = map(object({
    cores         = number
    memory        = number # ГБ
    core_fraction = number # % гарантированной доли CPU
    disk_size     = number # ГБ
    subnet_key    = string
    description   = string
  }))
  default = {
    # ── Data Platform ──────────────────────────────────────────────────────
    kafka = {
      cores         = 4
      memory        = 8
      core_fraction = 100
      disk_size     = 100
      subnet_key    = "data-platform"
      description   = "Apache Kafka — event bus, CDC-потоки"
    }
    airflow = {
      cores         = 4
      memory        = 8
      core_fraction = 100
      disk_size     = 80
      subnet_key    = "data-platform"
      description   = "Apache Airflow — оркестрация пайплайнов"
    }
    lakehouse = {
      cores         = 4
      memory        = 16
      core_fraction = 100
      disk_size     = 200
      subnet_key    = "data-platform"
      description   = "Lakehouse (Apache Iceberg) — доменные витрины"
    }
    datahub = {
      cores         = 2
      memory        = 4
      core_fraction = 50
      disk_size     = 50
      subnet_key    = "data-platform"
      description   = "DataHub — каталог данных, lineage"
    }
    selfservice-portal = {
      cores         = 2
      memory        = 4
      core_fraction = 50
      disk_size     = 30
      subnet_key    = "data-platform"
      description   = "Self-Service портал отчётности"
    }

    # ── Доменные сервисы ───────────────────────────────────────────────────
    clinic-core = {
      cores         = 4
      memory        = 8
      core_fraction = 100
      disk_size     = 100
      subnet_key    = "clinic"
      description   = "Medical Core — EHR, scheduling, billing"
    }
    fintech-app = {
      cores         = 4
      memory        = 8
      core_fraction = 100
      disk_size     = 80
      subnet_key    = "fintech"
      description   = "Финтех-сервисы — счета, кредиты, платежи"
    }
    ai-platform = {
      cores         = 8
      memory        = 32
      core_fraction = 100
      disk_size     = 200
      subnet_key    = "ai"
      description   = "AI Platform — обучение моделей, inference"
    }
    partner-onboarding = {
      cores         = 2
      memory        = 4
      core_fraction = 50
      disk_size     = 40
      subnet_key    = "partners"
      description   = "Partner Onboarding Zone — типовой ingestion"
    }
    backoffice-app = {
      cores         = 2
      memory        = 4
      core_fraction = 50
      disk_size     = 40
      subnet_key    = "backoffice"
      description   = "Внутренние операции — HR, инвентарь"
    }

    # ── Инфраструктурные ───────────────────────────────────────────────────
    bastion = {
      cores         = 2
      memory        = 2
      core_fraction = 20
      disk_size     = 15
      subnet_key    = "dmz"
      description   = "Bastion host — SSH-доступ в приватные подсети"
    }
    legacy-bridge = {
      cores         = 2
      memory        = 4
      core_fraction = 50
      disk_size     = 50
      subnet_key    = "data-platform"
      description   = "Legacy bridge — миграционный мост к DWH (SQL Server 2008)"
    }
  }
}

# ── SSH ──────────────────────────────────────────────────────────────────────

variable "ssh_public_key_path" {
  description = "Путь к публичному SSH-ключу для доступа к VM"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "vm_user" {
  description = "Имя пользователя для SSH-доступа к VM"
  type        = string
  default     = "ubuntu"
}
