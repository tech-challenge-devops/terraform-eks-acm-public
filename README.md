# terraform-eks-acm

Módulo Terraform que emite um **certificado TLS no AWS Certificate Manager (ACM)**
para o ToggleMaster, com validação por DNS no Route 53. O certificado é usado
pelo Network Load Balancer do Nginx Ingress, que encerra o HTTPS na borda.

Consumido pelo [`terraform-eks-infra`](https://github.com/tech-challenge-devops/terraform-eks-infra-public),
junto com o [`terraform-eks-dns`](https://github.com/tech-challenge-devops/terraform-eks-dns-public).

## Uso

```hcl
module "acm" {
  source = "git::https://github.com/tech-challenge-devops/terraform-eks-acm-public.git?ref=v1.0.0"

  domain_name               = "dev.techchallenge.cloud"
  subject_alternative_names = ["*.dev.techchallenge.cloud"]
  zone_id                   = module.dns.zone_id

  tags = local.common_tags
}
```

Com o curinga (`*.dev.techchallenge.cloud`), o mesmo certificado serve a
qualquer subdomínio do ambiente (`api.dev...`, `auth.dev...`).

## Variáveis

| Nome | Padrão | Descrição |
| --- | --- | --- |
| `domain_name` | — | Nome principal do certificado |
| `subject_alternative_names` | `[]` | Outros nomes (ex.: o curinga) |
| `zone_id` | `""` | Zona do Route 53 dos registros de validação |
| `validate` | `true` | Cria os registros e espera a emissão |
| `validation_timeout` | `45m` | Tempo máximo de espera |
| `key_algorithm` | `RSA_2048` | Algoritmo da chave |
| `tags` | `{}` | Tags |

## Outputs

`certificate_arn` (só sai depois da emissão), `domain_name` e
`validation_records` (para validar à mão quando o DNS não está no Route 53).

## Destroy

O certificado sai no `terraform destroy` do ambiente que o usa. Se o Load
Balancer ainda estiver com ele, a AWS recusa a exclusão: o
`terraform-eks-infra` remove o Nginx Ingress antes, pela ordem de
dependências.
