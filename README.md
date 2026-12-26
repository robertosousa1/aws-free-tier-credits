# aws-free-tier-credits

> **English summary:** Terraform modules to earn the extra **US$ 100** in AWS Free Tier credits
> (5 activities × US$ 20) with almost zero cost. Field notes from December 2026: resources created
> via Terraform/API **do count**, credit is granted **even if you destroy the resource right away**,
> and the Bedrock activity is done in the console (**Workbench**). Docs below are in Portuguese.

Desafios de créditos do AWS Free Tier como código: **5 atividades × US$ 20 = até US$ 100** em créditos extras,
além dos US$ 100 do cadastro. Cada desafio é um módulo Terraform independente: **suba, confira o crédito, destrua**.

> ⚠️ **Projeto não oficial**, sem vínculo com a AWS. Tudo aqui foi observado numa conta nova em
> **dezembro de 2026**; a AWS pode mudar regras, valores e telas a qualquer momento. Use por sua conta e
> risco e confira sempre o console. Licença [MIT](LICENSE).

## O que descobrimos (e não está na documentação)
- **Recursos criados por código contam.** Terraform/CLI/API completam as atividades, não só o fluxo guiado do console.
- **O crédito vem mesmo destruindo o recurso logo depois.** Criar e apagar em seguida (EC2, DynamoDB) foi suficiente.
- **Qualquer função Lambda conta** para "Criar uma aplicação web utilizando o AWS Lambda", sem precisar de Function URL.
- **O desafio do Bedrock é no console.** No console novo, o antigo *playground* se chama **Workbench**.
- **O status leva de minutos a ~30 min** para aparecer como "Ganho".
- **Contas novas usam o modelo de "Projetos"** (settings.aws.com): cada projeto é uma conta dentro de uma
  organização criada pela AWS, com **SCPs** que, no nosso caso, liberavam **só a região do projeto** e
  **bloqueavam senha de console para usuários IAM**. O login de pessoas é pela identidade do console, e na CLI
  pelo `aws login`.
- **⚠️ "Ativar recursos avançados"** em settings.aws.com encerra a elegibilidade às atividades. Deixe para depois.
- Na subnet padrão, `associate_public_ip_address = false` **não foi respeitado** e a instância ganhou IP
  público (cobrado por hora). O módulo de EC2 usa uma interface de rede separada para evitar isso.

## Os desafios (escolha 5 de 7)

| Desafio | Como | Custo aproximado |
|---|---|---|
| Configurar um orçamento (AWS Budgets) | `challenges/budget` | grátis |
| Criar uma aplicação web com AWS Lambda | `challenges/lambda-webapp` | ≈ US$ 0 (Always Free) |
| Criar a primeira tabela no DynamoDB | `challenges/dynamodb` | ≈ US$ 0 (Always Free) |
| Iniciar uma instância EC2 | `challenges/ec2` | ≈ US$ 0,01 |
| Usar um modelo no Bedrock (Workbench) | console, veja [`challenges/bedrock`](challenges/bedrock/README.md) | < US$ 0,001 |
| Criar um banco no Aurora ou RDS | `challenges/rds` | centavos (≈ 10 min para criar e 10 para apagar) |
| Aplicação full-stack com Amplify | não incluído | — |

Os 5 primeiros são os mais rápidos e baratos. **Só 5 contam** (teto de US$ 100): depois disso, os outros não dão mais crédito.

A lista com o status fica no console, no widget **"Ganhe até US$ 100 créditos a mais"**, e o saldo em
**settings.aws.com → Faturamento**.

### Regras
- Prazo: concluir as atividades em até **6 meses** após abrir a conta.
- O **plano gratuito** dura 6 meses (ou até os créditos acabarem); ao fim, a conta fecha, a menos que você
  migre para o plano pago. No plano pago, o saldo de créditos segue valendo até 12 meses após a criação da conta.
- O uso dos recursos é descontado dos créditos (é pouco, mas não é zero).

## Pré-requisitos
- [Terraform](https://developer.hashicorp.com/terraform/install) ≥ 1.6 e [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) ≥ 2.32.
- Login na CLI com a mesma identidade do console (sem access keys, sem root):
  ```bash
  aws login                 # abre o navegador; escolha o projeto
  aws sts get-caller-identity
  ```
- **Região**: os módulos usam `us-east-2` por padrão. Se o seu projeto estiver em outra região (veja a URL
  do console), passe `-var region=SUA-REGIAO` ou crie um `terraform.tfvars` com `region = "..."`.

## Como usar
```bash
cd challenges/dynamodb     # ou budget, lambda-webapp, ec2, rds
terraform init
terraform apply
# confira o widget de créditos (minutos a ~30 min) e depois:
terraform destroy
```
- **budget**: pede `alert_email`. Budgets são gratuitos; pode manter esse ativo como alerta de uso acima de US$ 1/mês.
- **lambda-webapp**: o `apply` mostra a `url`; abra no navegador (`?name=Seu Nome`).
- **ec2**: `t4g.micro`, sem IP público, sem portas abertas. O output `public_ip` deve ficar vazio.
- **rds**: PostgreSQL `db.t4g.micro`, sem backups nem snapshot final.

## Faxina
```bash
./scripts/check-leftovers.sh   # procura recursos esquecidos (REGIONS="..." ou ALL_REGIONS=1)
./scripts/credits.sh           # uso bruto x créditos no mês (cada chamada ao Cost Explorer custa US$ 0,01)
```

## Proteja a conta antes de começar
Os desafios custam centavos, mas um recurso esquecido não. Recomendado:
- Um budget de uso **bruto** (ignorando créditos) com alerta por e-mail: o módulo `challenges/budget` já faz isso.
- **Cost Anomaly Detection** ligado (gratuito).
- Destruir tudo no fim e rodar o `check-leftovers.sh`.

## Estrutura
```
challenges/<nome>/   um estado Terraform por desafio (apply → conferir → destroy)
scripts/             faxina e acompanhamento de créditos
```
O state do Terraform fica local e é ignorado pelo git (`*.tfstate`, `*.tfvars`).
