#!/usr/bin/env bash
# Mostra uso bruto x créditos aplicados no mês corrente (Cost Explorer).
# Obs.: cada chamada à API do Cost Explorer custa US$ 0,01.
set -euo pipefail
start=$(date -u +%Y-%m-01)
end=$(date -u -d "+1 day" +%Y-%m-%d 2>/dev/null || date -u -v+1d +%Y-%m-%d)

echo "Período: $start → $end"
aws ce get-cost-and-usage \
  --time-period Start="$start",End="$end" \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=RECORD_TYPE \
  --query 'ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]' \
  --output table
echo
echo "Saldo restante de créditos: Console → Billing and Cost Management → Credits"
