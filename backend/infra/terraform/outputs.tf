output "kubernetes_cluster_name" {
  value       = google_container_cluster.savaan_gke.name
  description = "GKE Cluster Name"
}

output "database_connection_name" {
  value       = google_sql_database_instance.postgres_ha.connection_name
  description = "Cloud SQL Connection Identifier Instance"
}

output "storage_bucket_url" {
  value       = google_storage_bucket.savaan_backups.url
  description = "Backups Cloud Bucket Address"
}
