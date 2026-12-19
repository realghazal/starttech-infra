# StartTech infrastructure

I built this repository for the StartTech enterprise CI/CD assessment. It contains the Terraform foundation for my EKS platform, private frontend bucket, CloudFront entry point, ECR repository, Redis cache, and the read-only grading identity.

## What I provision

I create `starttech-vpc` with two public and two private subnets in `10.0.0.0/16`. Public subnets carry the `kubernetes.io/role/elb=1` tag and private subnets carry `kubernetes.io/role/internal-elb=1`. The EKS cluster is `starttech-cluster` on Kubernetes 1.34 with the `starttech-node-group` managed group running two or more `t3.medium` workers. The node and cluster roles include the standard EKS policies from the assessment.

The frontend bucket is private and named with the required `starttech-frontend-bucket` prefix. CloudFront uses an OAC and the exact origin IDs `S3-Frontend` and `ALB-Backend`; the default behavior serves the SPA from S3 and `/api/*` is forwarded to the ALB without caching. SPA 403/404 responses return `/index.html` with HTTP 200. The backend image is stored in the immutable, scan-on-push `starttech-backend-api` ECR repository.

Redis is a single `cache.t3.micro` node called `starttech-redis` in private subnets. Its security group accepts port 6379 only from the EKS worker group. I also define `start-tech-grader` with the assessment’s read-only inspection policy and a GitHub Actions OIDC deploy role, so no long-lived credentials are committed to either repository.

## Apply

I copy `terraform.tfvars.example` to a local `terraform.tfvars`, set the ALB DNS name after the AWS Load Balancer Controller provisions the backend ingress, and run `scripts/deploy-infrastructure.sh`. The workflow runs format, validation, plan, and apply only for Terraform changes on `main`.

I keep state and variables local to the operator and never commit credentials, access keys, private keys, `.env` files, or Terraform state. Before handing over the environment I inspect the plan and outputs, then remove billable resources when the grading window is complete.
