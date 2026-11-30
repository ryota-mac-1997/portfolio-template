---
description: セルフチェック票を付けて PR を出す（G2）
argument-hint: <Issue番号>
---

Issue #$ARGUMENTS の PR を出してください。

1. `make test` と `make lint` が通ることを確認する。通らなければ直す。
2. 差分に秘密情報、実名の企業名、個人の生活情報がないか確認する。仕様ファイル（spec・design・contracts）が変わっていないか確認する。
3. ブランチを push する（`main` には push しない）。
4. `.github/PULL_REQUEST_TEMPLATE.md` の型で PR を作る。**G2 セルフチェック票（G2-01〜G2-10）を全項目埋める。** ✅ には根拠（テスト名・ファイルと行・CI のリンク）を書く。
5. セルフチェックで 🔴 の ❌ が残っていたら、PR は出さずに直す。直せない理由が仕様にあるなら、変更要求を起票してから PR に書く。
6. Issue のラベルを `review` に付け替える：`gh issue edit $ARGUMENTS --remove-label in-progress --add-label review`
7. PR の URL を報告する。マージはしない。

司令塔からレビュー票が返ってきたら、`gates.md` 1-4 の **対応表** で、全指摘に一度に返す。
