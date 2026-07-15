# Terraform Infrastructure Configuration for Savaan GKE & Database deployment
# Provider: Google Cloud Platform (GCP)

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# --- VPC NETWORK ---
resource "google_compute_network" "savaan_vpc" {
  name                    = "savaan-prod-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "savaan_subnet" {
  name          = "savaan-prod-subnet"
  ip_cidr_range = "10.0.0.0/20"
  network       = google_compute_network.savaan_vpc.id
  region        = var.region
}

# --- CLOUD SQL POSTGRES HA DATABASE ---
resource "google_sql_database_instance" "postgres_ha" {
  name             = "savaan-postgres-ha"
  database_version = "POSTGRES_15"
  region           = var.region

  settings {
    tier              = "db-custom-4-15360" # 4 vCPUs, 15GB RAM
    availability_type = "REGIONAL"          # Enables High Availability replication

    ip_configuration {
      ipv4_enabled    = true
      private_network = google_compute_network.savaan_vpc.id
    }

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
      start_time                     = "02:00"
    }
  }
}

# --- GKE KUBERNETES CLUSTER ---
resource "google_container_cluster" "savaan_gke" {
  name     = "savaan-gke-cluster"
  location = var.region

  network    = google_compute_network.savaan_vpc.id
  subnetwork = google_compute_subnetwork.savaan_subnet.id

  # Enables private nodes configuration
  ip_allocation_policy {
    cluster_ipv4_cidr_block  = "/14"
    services_ipv4_cidr_block = "/20"
  }

  # Split into custom node pools
  remove_default_node_pool = true
  initial_node_count       = 1
}

resource "google_container_node_pool" "savaan_nodes" {
  name       = "savaan-node-pool"
  location   = var.region
  cluster    = google_container_cluster.savaan_gke.name
  node_count = var.node_count

  node_config {
    preemptible  = false
    machine_type = "e2-standard-4" # 4 vCPUs, 16GB RAM

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }
}

# --- GOOGLE CLOUD STORAGE BUCKET FOR BACKUPS ---
resource "google_storage_bucket" "savaan_backups" {
  name          = "savaan-prod-backups-bucket"
  location      = var.region
  storage_class = "STANDARD"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }
}
