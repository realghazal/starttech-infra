module "networking" {
  source             = "./modules/networking"
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  tags               = var.tags
}

resource "aws_security_group" "eks_workers" {
  name_prefix = "starttech-eks-workers-"
  description = "Worker node security group for StartTech EKS"
  vpc_id      = module.networking.vpc_id
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(var.tags, {
    Name = "starttech-eks-workers"
  })
}

module "eks" {
  source                   = "./modules/eks"
  cluster_name             = "starttech-cluster"
  kubernetes_version       = "1.34"
  private_subnet_ids       = module.networking.private_subnet_ids
  worker_security_group_id = aws_security_group.eks_workers.id
  tags                     = var.tags
}

module "storage" {
  source      = "./modules/storage"
  bucket_name = var.frontend_bucket_name
  tags        = var.tags
}

module "database" {
  source                   = "./modules/database"
  vpc_id                   = module.networking.vpc_id
  private_subnet_ids       = module.networking.private_subnet_ids
  worker_security_group_id = aws_security_group.eks_workers.id
  tags                     = var.tags
}

module "cdn" {
  source                      = "./modules/cdn"
  bucket_regional_domain_name = module.storage.bucket_regional_domain_name
  bucket_arn                  = module.storage.bucket_arn
  alb_dns_name                = var.alb_dns_name
  tags                        = var.tags
}

resource "aws_iam_user" "start_tech_grader" {
  name = "start-tech-grader"
  tags = var.tags
}
resource "aws_iam_user_policy" "start_tech_grader_read_only" {
  name = "start-tech-grader-read-only"
  user = aws_iam_user.start_tech_grader.name
  policy = jsonencode({
    Version = "2012-10-17", Statement = [{
      Effect = "Allow", Action = [
        "s3:GetObject", "s3:ListBucket", "s3:GetBucketLocation", "cloudfront:GetDistribution", "cloudfront:ListDistributions",
        "eks:DescribeCluster", "eks:ListClusters", "eks:DescribeNodegroup", "eks:ListNodegroups", "elasticache:DescribeCacheClusters",
        "elasticache:DescribeReplicationGroups", "elasticache:DescribeCacheSubnetGroups", "iam:GetUser", "iam:ListAttachedUserPolicies"
      ], Resource = "*"
    }]
  })
}

data "aws_caller_identity" "current" {}
data "aws_iam_policy_document" "github_actions_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"]
    }
    actions = ["sts:AssumeRoleWithWebIdentity"]
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:realghazal/starttech-application:ref:refs/heads/main"]
    }
  }
}
resource "aws_iam_role" "github_actions" {
  name               = "starttech-github-actions"
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume.json
  tags               = var.tags
}
resource "aws_iam_role_policy" "github_actions" {
  role = aws_iam_role.github_actions.id
  name = "starttech-github-actions-deploy"
  policy = jsonencode({
    Version = "2012-10-17", Statement = [{
      Effect = "Allow", Action = ["s3:*", "cloudfront:CreateInvalidation", "ecr:*", "eks:DescribeCluster", "eks:ListClusters", "elasticloadbalancing:Describe*"], Resource = "*"
    }]
  })
}
