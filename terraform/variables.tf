variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "student_id" {
  type    = string
  default = "ALT-SOE-BAR-026-0036"
}
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}
variable "frontend_bucket_name" {
  type    = string
  default = "starttech-frontend-bucket-altsoe-bar-026-0036"
}
variable "alb_dns_name" {
  type        = string
  default     = ""
  description = "ALB DNS name created by the AWS Load Balancer Controller."
}
variable "tags" {
  type = map(string)
  default = {
    Project = "StartTech", ManagedBy = "Terraform"
  }
}
