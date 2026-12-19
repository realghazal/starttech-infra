output "vpc_id" {
  value = module.networking.vpc_id
}
output "eks_cluster_name" {
  value = module.eks.cluster_name
}
output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}
output "frontend_bucket_name" {
  value = module.storage.bucket_name
}
output "cloudfront_distribution_id" {
  value = module.cdn.distribution_id
}
output "ecr_repository_url" {
  value = module.storage.ecr_repository_url
}
output "redis_endpoint" {
  value = module.database.redis_endpoint
}
output "grader_user_arn" {
  value = aws_iam_user.start_tech_grader.arn
}
output "github_actions_role_arn" {
  value = aws_iam_role.github_actions.arn
}
