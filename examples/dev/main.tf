provider "aws" {
  region = "us-east-1"
}

# Em uso real, o zone_id vem de module.dns no terraform-eks-infra.
data "aws_route53_zone" "this" {
  name         = "techchallenge.cloud"
  private_zone = false
}

module "acm" {
  source = "../.."

  domain_name               = "dev.techchallenge.cloud"
  subject_alternative_names = ["*.dev.techchallenge.cloud"]
  zone_id                   = data.aws_route53_zone.this.zone_id

  tags = {
    Project     = "togglemaster"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

output "certificate_arn" {
  value = module.acm.certificate_arn
}
