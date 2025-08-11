#Output kubeconfig for kubectl Access
output "cluster_name" {
  value = aws_eks_cluster.microservice_cluster.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.microservice_cluster.endpoint
}

output "cluster_certificate_authority" {
  value = aws_eks_cluster.microservice_cluster.certificate_authority[0].data
}
