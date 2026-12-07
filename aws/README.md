# AWS: ALB / NLB listeners and CloudFront

Guide: [How to enable post-quantum TLS on AWS load balancers and CloudFront](https://o3.security/academy/enable-post-quantum-tls-aws-load-balancer-cloudfront)

**Not tested against AWS.** We created and changed no AWS resources. Policy names and behaviour come from AWS documentation, linked in the guide.

- `modify-listener.sh`: switches one listener to `ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09` (AWS's recommendation; the FIPS variant is `ELBSecurityPolicy-TLS13-1-2-Res-FIPS-PQ-2025-09`) and prints the old policy for rollback
- `listener.yaml`: CloudFormation HTTPS listener with `SslPolicy` set. Leaving it out gives `ELBSecurityPolicy-2016-08` (classical) from the CLI, CloudFormation and the CDK
- `verify.sh <hostname>`: read-only handshake checks against a hostname you own

CloudFront offers hybrid key exchange to viewers on every security policy with no configuration (TLS 1.3 only). AWS lists CloudFront-to-origin support as coming soon.
