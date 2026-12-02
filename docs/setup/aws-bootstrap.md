# AWS の初期設定（アカウントごとに一度だけ）

GitHub Actions から、**長期のアクセスキーを使わずに**（OIDC で）AWS にデプロイできるようにする手順です。
作業はすべて AWS コンソールの画面上で行います。アクセスキーは作りません。

## 0. 前提
- AWS アカウントを **無料プラン** で作成済み
- **AWS Organizations と Control Tower は有効にしない**（有効にすると無料プランから有料プランに自動で切り替わる）
- **リージョン**：新しいサインアップ体験（コンソールに「AWS (new)」と表示される）で作ったアカウントは、日本の住所だと **アジアパシフィック（シドニー）`ap-southeast-2`** に固定される。変えるには「高度な機能の有効化」が必要で、それには有料プランへの切り替え（取り消し不可）が要るため、**シドニーのまま使う**。従来のサインアップで作ったアカウントなら東京（`ap-northeast-1`）でよい。以下、手順のリージョンは自分のアカウントのものに読み替える

## 1. OIDC・デプロイ用ロール・予算アラームを作る（CloudFormation）

1. AWS コンソールで、リージョンが自分のアカウントのリージョン（AWS (new) ならシドニー）になっていることを確認する
2. CloudFormation →「スタックの作成」→「新しいリソースを使用（標準）」
3. 「テンプレートファイルのアップロード」で `infra/bootstrap/github-oidc.yaml` を選ぶ
4. スタック名：`portfolio-bootstrap`
5. パラメータ：
   - `GitHubOwner`：`ryota-mac-1997`（そのまま）
   - `RepositoryPattern`：`*`（そのまま。配下のリポジトリの main ブランチからのデプロイを許可）
   - `CreateOIDCProvider`：`true`（そのまま）
   - `CreateBudget`：無料プランなら `false`（そのまま）。有料プランなら `true` にして、`BudgetEmail` にメールアドレスを入れる
   - `MonthlyBudgetUSD`：`10`（そのまま）
6. 最後の画面で「AWS CloudFormation によって IAM リソースがカスタム名で作成される場合があることを承認します」にチェックして作成
7. 完了したら「出力」タブの `DeployRoleArn` の値を控える
8. （予算アラームを作った場合）確認メールが届いたら、承認リンクを押す

## 2. CDK のブートストラップ（CloudShell）

1. コンソール右上の CloudShell アイコン（`>_`）を開く
2. 次を実行する：

```bash
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION=$(aws configure get region || echo ap-southeast-2)
npx aws-cdk@latest bootstrap aws://${ACCOUNT_ID}/${REGION}
```

3. `Environment aws://…/<リージョン> bootstrapped.` と出れば完了

> 補足：CDK のブートストラップは、デプロイ用の S3 バケットと IAM ロール（`cdk-…`）を作ります。
> 1 で作った `github-actions-deploy` ロールは、この `cdk-…` ロールを引き受ける権限しか持ちません。

## 3. GitHub のリポジトリ変数を設定する

**テンプレート（portfolio-template）にだけ、手で1回設定する。** テーマごとのリポジトリには、Claude Code で開いたときに `scripts/setup-repo.sh` がテンプレートから自動でコピーする（起動時のフック `.claude/hooks/session-start.sh` が不足を見つける）。CDK のアプリがあるのに変数が無いと、Deploy は失敗して知らせる。

テンプレートの Settings → Secrets and variables → Actions →「Variables」タブ：

| 名前 | 値 |
|---|---|
| `AWS_DEPLOY_ROLE_ARN` | 1-7 で控えた `DeployRoleArn` |
| `AWS_REGION` | 自分のアカウントのリージョン（AWS (new) なら `ap-southeast-2`） |

※ これは「秘密情報」ではないので Variables に入れる。アクセスキーはどこにも登録しない。

## 4. 既存スタックの更新（テンプレートを直したとき）
CloudFormation →「portfolio-bootstrap」→「スタックを更新」→「既存テンプレートを置き換える」→ 新しい `github-oidc.yaml` をアップロード → パラメータはそのまま → 最後に IAM のチェックを入れて送信

## 5. 確認
- リポジトリの Actions →「Deploy」→「Run workflow」で手動実行し、`Configure AWS credentials (OIDC)` が成功すれば接続できている
- `Could not assume role with OIDC: Not authorized to perform sts:AssumeRoleWithWebIdentity` が出た場合は、GitHub の sub の形式を疑う。2026-07-15 以降に作ったリポジトリは `repo:OWNER@OWNER_ID/REPO@REPO_ID:ref:refs/heads/main` の形式になる。テンプレートは両方の形式を受け付けるが、`GitHubOwnerId` が正しいかを確認する
- `infra/cdk.json` がまだないテンプレートの段階では、デプロイ自体はスキップされる
