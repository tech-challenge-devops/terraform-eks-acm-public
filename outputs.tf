output "certificate_arn" {
  description = "ARN do certificado. Com validate = true, só fica disponível depois da emissão, então quem usa o ARN já recebe um certificado válido."
  value       = var.validate ? aws_acm_certificate_validation.this[0].certificate_arn : aws_acm_certificate.this.arn
}

output "domain_name" {
  description = "Nome principal do certificado"
  value       = aws_acm_certificate.this.domain_name
}

output "validation_records" {
  description = "Registros DNS de validação (para cadastrar à mão quando validate = false)"
  value = [
    for dvo in aws_acm_certificate.this.domain_validation_options : {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  ]
}
