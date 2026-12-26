# Desafio: "Utilizar um modelo de base no playground Amazon Bedrock" (US$ 20)

**Feito no console.** No console novo, o antigo *playground* se chama **Workbench**.

## Passo a passo (2 minutos, custo de frações de centavo)
1. Console, na região do seu projeto → **Amazon Bedrock**.
2. Menu lateral → **Workbench**.
3. Clique no lápis ao lado do modelo e escolha um **barato**: o **Amazon Nova Micro** custava
   US$ 0,035 / US$ 0,14 por milhão de tokens (entrada / saída) e não pede formulário de acesso.
   O padrão do Workbench pode ser um modelo grande e caro; troque antes de enviar.
4. Envie uma mensagem curta e espere a resposta.
   Exemplo real: 8 tokens de entrada + 56 de saída ≈ **US$ 0,000008**.
5. Confira o widget de créditos em ~30 min.

Não há recurso para destruir: o uso é cobrado por token e termina ali.

## Extra (não testado para o desafio): via CLI
```bash
./invoke.sh "Explique o que é AWS Budgets em uma frase."
```
