variable "vpc_id" {
  type = string
}
variable "private_subnet_ids" {
  type = list(string)
}
variable "worker_security_group_id" {
  type = string
}
variable "tags" {
  type = map(string)
}
resource "aws_security_group" "redis" {
  name_prefix = "starttech-redis-"
  description = "Redis access from EKS workers only"
  vpc_id      = var.vpc_id
  ingress {
    protocol        = "tcp"
    from_port       = 6379
    to_port         = 6379
    security_groups = [var.worker_security_group_id]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(var.tags, {
    Name = "starttech-redis"
  })
}
resource "aws_elasticache_subnet_group" "redis" {
  name       = "starttech-redis-subnets"
  subnet_ids = var.private_subnet_ids
  tags       = var.tags
}
resource "aws_elasticache_cluster" "redis" {
  cluster_id         = "starttech-redis"
  engine             = "redis"
  node_type          = "cache.t3.micro"
  num_cache_nodes    = 1
  port               = 6379
  subnet_group_name  = aws_elasticache_subnet_group.redis.name
  security_group_ids = [aws_security_group.redis.id]
  tags               = var.tags
}
output "redis_endpoint" {
  value = aws_elasticache_cluster.redis.cache_nodes[0].address
}
