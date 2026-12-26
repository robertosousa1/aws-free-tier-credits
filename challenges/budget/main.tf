# Desafio: "Configurar um orçamento de custos utilizando o AWS Budgets" (US$ 20)
# Budgets de custo são gratuitos. Este pode ficar ativo depois do desafio:
# avisa por e-mail quando o uso BRUTO do mês (antes dos créditos) passar de US$ 1.

variable "alert_email" {
  description = "E-mail que recebe o alerta."
  type        = string
}

resource "aws_budgets_budget" "challenge" {
  name         = "free-tier-challenge"
  budget_type  = "COST"
  limit_amount = "1"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  # No plano gratuito todo o uso é pago pelos créditos: um budget que considera
  # créditos ficaria sempre em ~US$ 0 e nunca alertaria.
  cost_types {
    include_credit = false
    include_refund = false
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.alert_email]
  }
}

output "budget" {
  value = aws_budgets_budget.challenge.name
}
