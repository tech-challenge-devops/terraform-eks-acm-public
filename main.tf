locals {
  # Um registro de validação por nome de domínio do certificado. A chave é o
  # domain_name porque ele já é conhecido no plan; o nome e o valor do registro
  # só existem depois que o ACM cria o certificado, então ficam só nos valores.
  # O domínio e o curinga (*.dominio) usam o mesmo CNAME: os dois recursos
  # gravam o mesmo registro e allow_overwrite evita o conflito.
  validation_records = {
    for dvo in aws_acm_certificate.this.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }
}

resource "aws_acm_certificate" "this" {
  domain_name               = var.domain_name
  subject_alternative_names = var.subject_alternative_names
  validation_method         = "DNS"
  key_algorithm             = var.key_algorithm

  tags = merge(var.tags, {
    Name = var.domain_name
  })

  # Ao trocar os nomes do certificado, o novo nasce antes de o antigo sair,
  # sem derrubar o Load Balancer que o usa.
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "validation" {
  for_each = var.validate ? local.validation_records : {}

  zone_id         = var.zone_id
  name            = each.value.name
  type            = each.value.type
  ttl             = 60
  records         = [each.value.record]
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "this" {
  count = var.validate ? 1 : 0

  certificate_arn         = aws_acm_certificate.this.arn
  validation_record_fqdns = [for r in aws_route53_record.validation : r.fqdn]

  timeouts {
    create = var.validation_timeout
  }
}
