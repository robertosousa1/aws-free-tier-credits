#!/usr/bin/env bash
# Procura recursos que costumam gerar cobrança esquecida. Só faz leitura.
# Padrão: us-east-2 (única região liberada pela SCP do projeto).
#   REGIONS="us-east-2 us-east-1" ./check-leftovers.sh   # regiões específicas
#   ALL_REGIONS=1 ./check-leftovers.sh                   # todas as regiões habilitadas
set -uo pipefail

# Nomes a ignorar (recursos permanentes seus, que não são sobras), em regex:
#   IGNORE='^minha-funcao$|^minha-tabela$' ./check-leftovers.sh
IGNORE="${IGNORE:-^$}"

if [[ "${ALL_REGIONS:-0}" == "1" ]]; then
  regions=$(aws ec2 describe-regions --query 'Regions[].RegionName' --output text)
else
  regions="${REGIONS:-us-east-2}"
fi
found=0

report() { # $1=region $2=label $3=output
  local out
  out=$(printf '%s\n' "$3" | grep -v -E "$IGNORE" | grep -v -E '^(None)?$')
  if [[ -n "$out" ]]; then
    printf '⚠️  [%s] %s:\n%s\n\n' "$1" "$2" "$out"
    found=1
  fi
}

for r in $regions; do
  report "$r" "EC2 instances (não terminadas)" "$(aws ec2 describe-instances --region "$r" \
    --filters Name=instance-state-name,Values=pending,running,stopping,stopped \
    --query 'Reservations[].Instances[].[InstanceId,InstanceType,State.Name]' --output text 2>/dev/null)"
  report "$r" "EBS volumes" "$(aws ec2 describe-volumes --region "$r" \
    --query 'Volumes[].[VolumeId,Size,State]' --output text 2>/dev/null)"
  report "$r" "EBS snapshots (seus)" "$(aws ec2 describe-snapshots --region "$r" --owner-ids self \
    --query 'Snapshots[].[SnapshotId,VolumeSize,StartTime]' --output text 2>/dev/null)"
  report "$r" "Elastic IPs" "$(aws ec2 describe-addresses --region "$r" \
    --query 'Addresses[].[PublicIp,AllocationId,InstanceId]' --output text 2>/dev/null)"
  report "$r" "NAT Gateways" "$(aws ec2 describe-nat-gateways --region "$r" \
    --filter Name=state,Values=pending,available \
    --query 'NatGateways[].[NatGatewayId,State]' --output text 2>/dev/null)"
  report "$r" "Load Balancers" "$(aws elbv2 describe-load-balancers --region "$r" \
    --query 'LoadBalancers[].[LoadBalancerName,Type]' --output text 2>/dev/null)"
  report "$r" "RDS instances" "$(aws rds describe-db-instances --region "$r" \
    --query 'DBInstances[].[DBInstanceIdentifier,DBInstanceClass,DBInstanceStatus]' --output text 2>/dev/null)"
  report "$r" "RDS snapshots manuais" "$(aws rds describe-db-snapshots --region "$r" --snapshot-type manual \
    --query 'DBSnapshots[].[DBSnapshotIdentifier,AllocatedStorage]' --output text 2>/dev/null)"
  report "$r" "Aurora clusters" "$(aws rds describe-db-clusters --region "$r" \
    --query 'DBClusters[].[DBClusterIdentifier,Status]' --output text 2>/dev/null)"
  report "$r" "Lambda functions" "$(aws lambda list-functions --region "$r" \
    --query 'Functions[].[FunctionName]' --output text 2>/dev/null)"
  report "$r" "DynamoDB tables" "$(aws dynamodb list-tables --region "$r" \
    --query 'TableNames[].[@]' --output text 2>/dev/null)"
done

if [[ $found -eq 0 ]]; then
  echo "✅ Nada encontrado. Conta limpa."
fi
