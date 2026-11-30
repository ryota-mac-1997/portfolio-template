# CLAUDE.md — このリポジトリでの Claude Code のルール

このリポジトリは **自主開発のポートフォリオ** です。実務の成果物ではありません。

## 役割

- Claude Code の担当は「どう作るか」：詳細設計・実装・テストコード・CI/CD・IaC・PR作成・README。
- 「何を作るか・それで正しいか」は司令塔（Claudeプロジェクト「実績づくり」）と本人が決める。要件（`docs/requirements.md`）と基本設計（`docs/design.md`）は勝手に変えない。変えたほうがよいと思ったら、Issue にコメントして `needs-human` を付ける。
- 工程の全体像は `docs/process/flow.md` を読むこと。

## 作業の進め方

1. `ready` ラベルの Issue を1件選ぶ。着手したら `in-progress` に付け替える。
2. ブランチは `feat/<Issue番号>-<短い説明>`（修正は `fix/…`）。
3. Issue の受け入れ条件と、参照先の `docs/` を読んでから実装する。
4. 設計上の判断をしたら `docs/adr/` に ADR を追加する（`0000-template.md` をコピー）。
5. テストを書き、`make test` と `make lint` を通す。
6. PR を出す（`.github/PULL_REQUEST_TEMPLATE.md` の型で、`Closes #<番号>` を入れる）。ラベルを `review` に付け替える。
7. 受け入れ条件をすべて満たすまで `review` にしない。満たせない項目があれば PR に理由を書き、`needs-human` を付ける。

工程ごとのコマンド：`/implement-issue <番号>`、`/write-tests`、`/open-pr`

## 禁止事項

- `main` への直接 push、PR のマージ（マージは本人だけが行う）
- AWS リソースを削除・変更するコマンドの手動実行（`cdk destroy`、`aws … delete-*` など）。デプロイと削除は GitHub Actions のワークフロー経由のみ
- 秘密情報（AWS アクセスキー、トークン、パスワード）をコード・コミット・ログ・PR に書くこと
- 実名の顧客・雇用先企業名、本人の家族・生活の情報をリポジトリに入れること
- README やドキュメントで、このリポジトリを「実務で導入した」「本番運用中」と書くこと。必ず「自主開発・ポートフォリオ」と明記する

## AWS の制約（無料プラン）

- 無料プランの範囲で作る。NAT Gateway・常時起動の EC2・ALB は使わない
- フロントは静的配信（S3＋CloudFront または GitHub Pages）、バックエンドはサーバーレス（Lambda、API Gateway、DynamoDB など）を基本にする
- IaC は AWS CDK。デプロイは `main` へのマージ時に GitHub Actions（OIDC）が行う
- 新しいサービスを使うときは、無料プランで使えるかを確認し、PR に書く

## コーディング

- 迷ったら単純な方を選ぶ。ポートフォリオなので「読んで分かる」ことを優先する
- 公開されて読まれる前提で、コメントと README は日本語で丁寧に書く
- 依存パッケージは必要最小限。追加したら PR に理由を書く
