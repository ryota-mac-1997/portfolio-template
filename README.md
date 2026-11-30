# portfolio-template

AI駆動開発のポートフォリオ用テンプレートリポジトリです（**自主開発**）。
テーマごとのリポジトリは、このテンプレートから作成します。

## このテンプレートで示していること

生成AIを場当たり的に使うのではなく、**工程ごとにAIの役割・入力・出力・チェック観点・人の承認を定義した開発フロー** で開発しています。

- 工程定義：[`docs/process/flow.md`](docs/process/flow.md)
- Claude Code のルール：[`CLAUDE.md`](CLAUDE.md)
- 工程ごとのコマンド：[`.claude/commands/`](.claude/commands/)
- ガードレール（main への push・マージ禁止、コミット前テスト）：[`.claude/settings.json`](.claude/settings.json)、[`.claude/hooks/guard.sh`](.claude/hooks/guard.sh)

```
 本人 ──指示──▶ 司令塔（Claude）：要件・設計・Issue化・レビュー
                  │ Issue（ready）            ▲ PR（review）
                  ▼                           │
               Claude Code：実装・テスト・IaC ┘
 本人 ──マージ──▶ GitHub Actions（OIDC）──▶ AWS
```

## 構成

```
├─ CLAUDE.md               Claude Code のルール
├─ docs/
│   ├─ process/flow.md     工程定義
│   ├─ requirements.md     要件定義（テンプレート）
│   ├─ design.md           基本設計（テンプレート）
│   ├─ test-plan.md        テスト計画（テンプレート）
│   ├─ adr/                設計判断の記録
│   └─ setup/              AWS の初期設定手順
├─ .claude/                コマンド・権限・フック
├─ .github/                Issue／PR テンプレート、CI・デプロイ・削除ワークフロー
├─ infra/bootstrap/        OIDC・デプロイ用ロール・予算アラーム（CloudFormation）
├─ scripts/setup-labels.sh 工程管理ラベルの作成
└─ Makefile                test / lint / deploy / destroy
```

## テーマ用リポジトリの作り方

1. GitHub で「Use this template」から新しいリポジトリを作る（最初は非公開）
2. `scripts/setup-labels.sh <owner>/<repo>` でラベルを作る
3. Settings → Actions → Variables に `AWS_DEPLOY_ROLE_ARN` と `AWS_REGION` を設定（[`docs/setup/aws-bootstrap.md`](docs/setup/aws-bootstrap.md)）
4. `docs/requirements.md` と `docs/design.md` を埋め、`Makefile` の `test` / `lint` をテーマに合わせて設定する

## AWS について

- 無料プランの範囲で作ります（NAT Gateway・常時起動の EC2・ALB は使いません）
- GitHub Actions から AWS へは OIDC で接続し、長期のアクセスキーは使いません
- デプロイは `main` へのマージ時のみ。マージは本人が行います

---

このリポジトリは個人の自主開発・ポートフォリオです。
