# portfolio-template

AI駆動開発のポートフォリオ用テンプレートリポジトリです（**自主開発**）。
テーマごとのリポジトリは、このテンプレートから作成します。

## このテンプレートで示していること

生成AIを場当たり的に使うのではなく、**工程ごとにAIの役割・入力・出力・チェック観点・人の承認を定義した開発フロー** で開発しています。

- 工程定義：[`docs/process/flow.md`](docs/process/flow.md)
- ゲートとレビュー票：[`docs/process/gates.md`](docs/process/gates.md)
- 仕様の凍結と変更：[`docs/process/change-control.md`](docs/process/change-control.md)
- Claude Code のルール：[`CLAUDE.md`](CLAUDE.md)
- 工程ごとのコマンド：[`.claude/commands/`](.claude/commands/)
- ガードレール（main への push・マージ禁止、コミット前テスト）：[`.claude/settings.json`](.claude/settings.json)、[`.claude/hooks/guard.sh`](.claude/hooks/guard.sh)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/flow-dark.svg">
  <img alt="GitHubでの運用フロー（本人・司令塔・Claude Code・GitHub Actionsの4レーン、12ステップ）" src="docs/images/flow-light.svg" width="680">
</picture>

各ステップの中身は [`docs/process/flow.md`](docs/process/flow.md) を参照。

## 文書は最小限

テーマごとの文書は **`docs/spec.md`（何を作るか）・`docs/design.md`（どう作るか）・`contracts/`（API とデータの正本）だけ** です。
仕様は G1 ゲートで固め切って凍結し、変更は変更要求を通して節目でまとめて反映します。仕様書の版が v7、v8 と増え続けない作りにしています。

## 構成

```
├─ CLAUDE.md               Claude Code のルール
├─ docs/
│   ├─ process/            工程定義・ゲート・仕様の変更管理
│   ├─ spec.md             仕様（テンプレート）
│   ├─ design.md           設計（テンプレート）
│   └─ setup/              AWS の初期設定手順
├─ contracts/              API・データの正本（OpenAPI など）
├─ .claude/                コマンド・権限・フック
├─ .github/                Issue／PR テンプレート、CI・デプロイ・削除ワークフロー
├─ infra/bootstrap/        OIDC・デプロイ用ロール・予算アラーム（CloudFormation）
├─ scripts/setup-labels.sh 工程管理ラベルの作成
└─ Makefile                test / lint / deploy / destroy
```

## テーマ用リポジトリの作り方

1. GitHub で「Use this template」から新しいリポジトリを作る（最初は非公開）
2. 手元にクローンし、Claude Code で開く。起動時のフックが初期設定（ラベルと Actions の変数 `AWS_DEPLOY_ROLE_ARN`・`AWS_REGION`）を確かめ、足りなければ Claude Code が `scripts/setup-repo.sh` で入れる（変数はテンプレートからコピー。[`docs/setup/aws-bootstrap.md`](docs/setup/aws-bootstrap.md)）
3. 司令塔が `docs/spec.md`・`docs/design.md`・`contracts/` を作り、G1 を通す。`Makefile` の `test` / `lint` をテーマに合わせて設定する

## AWS について

- 無料プランの範囲で作ります（NAT Gateway・常時起動の EC2・ALB は使いません）
- GitHub Actions から AWS へは OIDC で接続し、長期のアクセスキーは使いません
- デプロイは `main` へのマージ時のみ。マージは本人が行います

## フィードバック

不具合・改善案・質問は [Issue](../../issues/new/choose) で教えてください。Pull Request は受け付けていません（[CONTRIBUTING.md](CONTRIBUTING.md)）。フォークして自由に使っていただいて構いません（[MIT License](LICENSE)）。

---

このリポジトリは個人の自主開発・ポートフォリオです。
