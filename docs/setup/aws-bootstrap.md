# AWS の初期設定（アカウントごとに一度だけ）

GitHub Actions から、**長期のアクセスキーを使わずに**（OIDC で）AWS にデプロイできるようにする手順です。
作業はすべて AWS コンソールの画面上で行います。アクセスキーは作りません。

## 0. 前提
- AWS アカウントを **無料プラン** で作成済み
- ルートユーザーに MFA を設定済み
- **AWS Organizations と Control Tower は有効にしない**（有効にすると無料プランから有料プランに自動で切り替わる）
- リージョンは東京（ap-northeast-1）

## 1. OIDC・デプロイ用ロール・予算アラームを作る（CloudFormation）

1. AWS コンソールで、リージョンが「アジアパシフィック（東京）」になっていることを確認する
2. CloudFormation →「スタックの作成」→「新しいリソースを使用（標準）」
3. 「テンプレートファイルのアップロード」で `infra/bootstrap/github-oidc.yaml` を選ぶ
4. スタック名：`portfolio-bootstrap`
5. パラメータ：
   - `GitHubOwner`：`ryota-mac-1997`（そのまま）
   - `RepositoryPattern`：`*`（そのまま。配下のリポジトリの main ブランチからのデプロイを許可）
   - `CreateOIDCProvider`：`true`（そのまま）
   - `BudgetEmail`：予算アラームを受け取るメールアドレス
   - `MonthlyBudgetUSD`：`10`（そのまま）
6. 最後の画面で「AWS CloudFormation によって IAM リソースがカスタム名で作成される場合があることを承認します」にチェックして作成
7. 完了したら「出力」タブの `DeployRoleArn` の値を控える
8. 予算アラームの確認メールが届いたら、承認リンクを押す（届かない場合はスキップしてよい）

## 2. CDK のブートストラップ（CloudShell）

1. コンソール右上の CloudShell アイコン（`>_`）を開く（リージョンは東京のまま）
2. 次を実行する：

```bash
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
npx aws-cdk@latest bootstrap aws://${ACCOUNT_ID}/ap-northeast-1
```

3. `Environment aws://…/ap-northeast-1 bootstrapped.` と出れば完了

> 補足：CDK のブートストラップは、デプロイ用の S3 バケットと IAM ロール（`cdk-…`）を作ります。
> 1 で作った `github-actions-deploy` ロールは、この `cdk-…` ロールを引き受ける権限しか持ちません。

## 3. GitHub のリポジトリ変数を設定する

テーマごとのリポジトリで、Settings → Secrets and variables → Actions →「Variables」タブ：

| 名前 | 値 |
|---|---|
| `AWS_DEPLOY_ROLE_ARN` | 1-7 で控えた `DeployRoleArn` |
| `AWS_REGION` | `ap-northeast-1` |

※ これは「秘密情報」ではないので Variables に入れる。アクセスキーはどこにも登録しない。

## 4. 確認
- リポジトリの Actions →「Deploy」→「Run workflow」で手動実行し、`Configure AWS credentials (OIDC)` が成功すれば接続できている
- `infra/cdk.json` がまだないテンプレートの段階では、デプロイ自体はスキップされる
