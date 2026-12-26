# Desafio: "Launch an instance using Amazon EC2" (US$ 20)
# Custo: t4g.micro + 8 GB gp3, centavos por hora, abatidos dos créditos.
# Fluxo: apply -> esperar o desafio aparecer como "Completed" -> destroy.

data "aws_ssm_parameter" "al2023_arm64" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
}

data "aws_vpc" "default" {
  default = true
}

# SG sem nenhuma regra de entrada: ninguém acessa a instância.
resource "aws_security_group" "no_ingress" {
  name        = "free-tier-ec2-no-ingress"
  description = "Sem entrada; saida liberada"
  vpc_id      = data.aws_vpc.default.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "challenge" {
  ami                    = data.aws_ssm_parameter.al2023_arm64.value
  instance_type          = "t4g.micro"
  vpc_security_group_ids = [aws_security_group.no_ingress.id]

  # Sem IP público: IPv4 público é cobrado por hora e não é necessário aqui.
  associate_public_ip_address = false

  metadata_options {
    http_tokens = "required" # IMDSv2
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    delete_on_termination = true # evita volume EBS órfão
    encrypted             = true
  }

  tags = {
    Name = "free-tier-challenge"
  }
}

output "instance_id" {
  value = aws_instance.challenge.id
}
