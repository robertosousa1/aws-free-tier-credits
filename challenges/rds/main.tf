# Desafio: "Create an Amazon RDS database" (US$ 20)
# Configuração mínima: db.t4g.micro, Single-AZ, 20 GB, sem backups/snapshot.
# A criação leva ~5-10 min e a exclusão também.

resource "random_password" "master" {
  length  = 24
  special = false
}

resource "aws_db_instance" "challenge" {
  identifier     = "free-tier-challenge"
  engine         = "postgres"
  instance_class = "db.t4g.micro"

  allocated_storage     = 20
  max_allocated_storage = 0 # sem autoscaling de disco
  storage_type          = "gp2"
  storage_encrypted     = true

  db_name  = "challenge"
  username = "challenge_admin"
  password = random_password.master.result # fica só no tfstate local (gitignored)

  multi_az                     = false
  publicly_accessible          = false
  performance_insights_enabled = false
  monitoring_interval          = 0

  backup_retention_period  = 0    # sem backups automáticos
  skip_final_snapshot      = true # destroy não deixa snapshot cobrando
  delete_automated_backups = true
  deletion_protection      = false
  apply_immediately        = true
}

output "endpoint" {
  value = aws_db_instance.challenge.address
}
