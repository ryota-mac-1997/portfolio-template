---
description: PR を出して、司令塔のレビュー待ちにする（工程6）
argument-hint: <Issue番号>
---

Issue #$ARGUMENTS の PR を出してください。

1. `make test` と `make lint` が通ることを確認する。通らなければ PR を出さずに直す。
2. 差分に秘密情報（キー、トークン、パスワード）、実名の企業名、個人の生活情報が入っていないか確認する。
3. ブランチを push する（`main` には push しない）。
4. `.github/PULL_REQUEST_TEMPLATE.md` の型で PR を作る：
   - `Closes #$ARGUMENTS`
   - 変更点
   - 受け入れ条件のチェックリスト（満たしたものに ✅、満たせなかったものは理由）
   - テスト結果（`make test` の要約）
   - 未解決の点・判断に迷った点
   - スクリーンショット（画面がある場合）
5. Issue のラベルを `review` に付け替える：`gh issue edit $ARGUMENTS --remove-label in-progress --add-label review`
6. 受け入れ条件を満たせていない項目があれば、`needs-human` も付ける。
7. PR の URL を報告する。マージはしない（マージは本人が行う）。
