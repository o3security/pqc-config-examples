#!/usr/bin/env bash
# Switch one ALB HTTPS or NLB TLS listener to AWS's recommended hybrid
# post-quantum policy. Prints the current policy first so you can roll back.
# NOT run by us against AWS; syntax from the AWS CLI reference.
#   ./modify-listener.sh <listener-arn> [policy]
set -euo pipefail
arn=${1:?listener ARN}
policy=${2:-ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09}
echo "current: $(aws elbv2 describe-listeners --listener-arns "$arn" --query 'Listeners[0].SslPolicy' --output text)"
aws elbv2 modify-listener --listener-arn "$arn" --ssl-policy "$policy" \
  --query 'Listeners[0].[ListenerArn,SslPolicy]' --output text
echo "rollback: aws elbv2 modify-listener --listener-arn $arn --ssl-policy <previous policy>"
