variable "bucket_name" {
  type = string
}
variable "tags" {
  type = map(string)
}
resource "aws_s3_bucket" "frontend" {
  bucket = var.bucket_name
  tags = merge(var.tags, {
    Name = "starttech-frontend-bucket"
  })
}
resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket                  = aws_s3_bucket.frontend.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_ownership_controls" "frontend" {
  bucket = aws_s3_bucket.frontend.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}
resource "aws_ecr_repository" "backend" {
  name = "starttech-backend-api"
  image_scanning_configuration {
    scan_on_push = true
  }
  image_tag_mutability = "IMMUTABLE"
  tags                 = var.tags
}
output "bucket_name" {
  value = aws_s3_bucket.frontend.bucket
}
output "bucket_arn" {
  value = aws_s3_bucket.frontend.arn
}
output "bucket_regional_domain_name" {
  value = aws_s3_bucket.frontend.bucket_regional_domain_name
}
output "ecr_repository_url" {
  value = aws_ecr_repository.backend.repository_url
}
