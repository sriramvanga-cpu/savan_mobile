variable "project_id" {
  type        = string
  description = "GCP Project ID"
  default     = "savaan-ambient-intelligence"
}

variable "region" {
  type        = string
  description = "GCP Deployment Region"
  default     = "us-central1"
}

variable "node_count" {
  type        = number
  description = "Initial nodes count per GKE zone"
  default     = 2
}
