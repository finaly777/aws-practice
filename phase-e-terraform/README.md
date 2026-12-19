# Phase E Terraform starter

この構成は研修用のネットワーク・セキュリティグループのTerraformひな形です。
AWSリソースの作成（plan/apply）は行わず、fmt/validateまでを実施してください。

## 前提

- Terraform 1.5以上
- AWS Provider 5.x
- リージョン：ap-northeast-1
- VPC：10.20.0.0/16
- HQネットワーク：10.0.0.0/16と重複させない

## 実行手順

```bash
cd terraform/envs/prod
terraform init -backend=false
terraform fmt -recursive -check
terraform validate
```

`terraform.tfvars.example`を参考に、ローカル確認用の`terraform.tfvars`を作成してもよいですが、実際のAWS環境に適用しないでください。

## 注意事項

- このコードは研修用の初期実装です。AWSへの適用前に必ずレビューしてください。
- NAT GatewayはAZごとに1つ作成する設計です。作成・利用には料金が発生します。
- ALBのHTTPS証明書、実際のアプリケーションポート、決済事業者の接続先CIDRは別途確認が必要です。
- ECSアプリのHTTPS送信ルールは現時点で`0.0.0.0/0`です。実運用では接続先やVPC Endpointの利用状況を確認して、送信先を絞り込んでください。
- ECR Interface Endpointのセキュリティグループは、研修用としてVPC CIDRからのHTTPSを許可しています。実運用ではECSタスクのSGなどに限定してください。
- RDSやECS、ALB本体は今回の必須実装範囲外です。今回の対象はnetworkとsecurityモジュールです。
- `terraform.tfstate`、`terraform.tfstate.backup`、`.terraform/`、`terraform.tfvars`はGitにコミットしないでください。
