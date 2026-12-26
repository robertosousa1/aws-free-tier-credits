# Desafio: "Create a table using Amazon DynamoDB" (US$ 20), adicionado em dez/2026.
# On-demand: sem capacidade provisionada, custo zero se não houver uso.

resource "aws_dynamodb_table" "challenge" {
  name         = "free-tier-challenge"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "pk"

  attribute {
    name = "pk"
    type = "S"
  }

  deletion_protection_enabled = false
}

# Um item de exemplo, caso o desafio também exija escrita na tabela.
resource "aws_dynamodb_table_item" "hello" {
  table_name = aws_dynamodb_table.challenge.name
  hash_key   = aws_dynamodb_table.challenge.hash_key
  item = jsonencode({
    pk  = { S = "hello" }
    msg = { S = "criado via terraform" }
  })
}

output "table" {
  value = aws_dynamodb_table.challenge.name
}
