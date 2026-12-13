variable "domain_name" {
  description = "Nome principal do certificado (ex.: dev.techchallenge.cloud)"
  type        = string
}

variable "subject_alternative_names" {
  description = "Outros nomes cobertos pelo certificado (ex.: [\"*.dev.techchallenge.cloud\"])"
  type        = list(string)
  default     = []
}

variable "zone_id" {
  description = "ID da zona do Route 53 onde ficam os registros de validação"
  type        = string
  default     = ""
}

variable "validate" {
  description = "Cria os registros de validação no Route 53 e espera o certificado ficar emitido. Use false se o DNS não estiver no Route 53 (aí a validação é manual)."
  type        = bool
  default     = true
}

variable "validation_timeout" {
  description = "Tempo máximo de espera pela emissão do certificado"
  type        = string
  default     = "45m"
}

variable "key_algorithm" {
  description = "Algoritmo da chave do certificado"
  type        = string
  default     = "RSA_2048"
}

variable "tags" {
  description = "Tags aplicadas ao certificado"
  type        = map(string)
  default     = {}
}
