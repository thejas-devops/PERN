
output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "cluster_arn" {
  value = aws_eks_cluster.main.arn
}

output "node_group_name" {
  value = aws_eks_node_group.main.node_group_name
}

output "node_role_arn" {
  value = aws_iam_role.eks_node_role.arn
}

output "private_subnet_ids" {
  value = local.private_subnet_ids
}
