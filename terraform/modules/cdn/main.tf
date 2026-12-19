variable "bucket_regional_domain_name" {
  type = string
}
variable "bucket_arn" {
  type = string
}
variable "alb_dns_name" {
  type = string
}
variable "tags" {
  type = map(string)
}
resource "aws_cloudfront_origin_access_control" "frontend" {
  name                              = "starttech-frontend-oac"
  description                       = "CloudFront access to the private StartTech S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}
resource "aws_cloudfront_distribution" "this" {
  enabled             = true
  comment             = "StartTech unified frontend and backend distribution"
  default_root_object = "index.html"
  origin {
    domain_name              = var.bucket_regional_domain_name
    origin_id                = "S3-Frontend"
    origin_access_control_id = aws_cloudfront_origin_access_control.frontend.id
  }
  dynamic "origin" {
    for_each = var.alb_dns_name == "" ? [] : [var.alb_dns_name]
    content {
      domain_name = origin.value
      origin_id   = "ALB-Backend"
      custom_origin_config {
        http_port              = 80
        https_port             = 443
        origin_protocol_policy = "http-only"
        origin_ssl_protocols   = ["TLSv1.2"]
      }
    }
  }
  default_cache_behavior {
    target_origin_id       = "S3-Frontend"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }
  dynamic "ordered_cache_behavior" {
    for_each = var.alb_dns_name == "" ? [] : [1]
    content {
      path_pattern           = "/api/*"
      target_origin_id       = "ALB-Backend"
      viewer_protocol_policy = "redirect-to-https"
      allowed_methods        = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
      cached_methods         = ["GET", "HEAD"]
      min_ttl                = 0
      default_ttl            = 0
      max_ttl                = 0
      forwarded_values {
        query_string = true
        headers      = ["*"]
        cookies {
          forward = "all"
        }
      }
    }
  }
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
  viewer_certificate {
    cloudfront_default_certificate = true
  }
  custom_error_response {
    error_code         = 403
    response_code      = 200
    response_page_path = "/index.html"
  }
  custom_error_response {
    error_code         = 404
    response_code      = 200
    response_page_path = "/index.html"
  }
  tags = var.tags
}
resource "aws_s3_bucket_policy" "frontend" {
  bucket = var.bucket_arn
  policy = jsonencode({
    Version = "2012-10-17", Statement = [{
      Sid = "AllowCloudFrontServicePrincipalReadOnly", Effect = "Allow", Principal = {
        Service = "cloudfront.amazonaws.com"
        }, Action = "s3:GetObject", Resource = "${var.bucket_arn}/*", Condition = {
        StringEquals = {
          "AWS:SourceArn" = aws_cloudfront_distribution.this.arn
        }
      }
    }]
  })
}
output "distribution_id" {
  value = aws_cloudfront_distribution.this.id
}
