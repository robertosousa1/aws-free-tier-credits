#!/usr/bin/env bash
# Chamada de exemplo à API Converse do Bedrock. Para o desafio, use o Workbench no console.
set -euo pipefail
PROMPT="${1:-Olá! Responda em uma frase.}"
REGION="${AWS_REGION:-us-east-2}"
# Perfil de inferência cross-region de um modelo barato; troque se quiser.
MODEL_ID="${MODEL_ID:-us.amazon.nova-micro-v1:0}"

aws bedrock-runtime converse \
  --region "$REGION" \
  --model-id "$MODEL_ID" \
  --messages "$(jq -n --arg p "$PROMPT" '[{role:"user",content:[{text:$p}]}]')" \
  --inference-config '{"maxTokens":200}' \
  --query 'output.message.content[0].text' --output text
