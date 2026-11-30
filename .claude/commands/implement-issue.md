---
description: 着手前チェック → 実装 → テスト（Issue を1件）
argument-hint: <Issue番号>
---

Issue #$ARGUMENTS を実装してください。

## 1. 着手前チェック（gates.md 4章）
1. `gh issue view $ARGUMENTS` で Issue を読む。ラベルが `ready` でなければ止まって理由を報告する。
2. R-01〜R-05 を全部確認する。
3. 不足が1つでもあれば：
   - 不足をすべて1つのコメントにまとめて Issue に書く（何が足りないか、何があれば着手できるか）
   - `gh issue edit $ARGUMENTS --remove-label ready` で `ready` を外す
   - ここで止まる。推測で埋めて着手しない

## 2. 実装
1. `gh issue edit $ARGUMENTS --remove-label ready --add-label in-progress`
2. ブランチ `feat/$ARGUMENTS-<短い説明>` を切る。
3. 参照先の `docs/spec.md`・`docs/design.md`・`contracts/` を読み、受け入れ条件を1つずつ満たす。
4. 仕様ファイル（spec・design・contracts）は変えない。変えないと満たせなければ、実装を止めて変更要求 Issue を起票し（`.github/ISSUE_TEMPLATE/change-request.md`）、この Issue にリンクをコメントする。
5. 仮に済ませる部分は `TODO(仮):#<解消Issue番号>` を書き、`仮実装` ラベルの解消 Issue を作る。
6. Issue の範囲外の変更はしない。気づいたことは別 Issue に起票する。

## 3. テスト
1. 受け入れ条件1つにつき、少なくとも1つのテストを書く。テスト名かコメントに受け入れ条件ID（F-xx）を書く。
2. spec のテスト観点に沿って、正常・境界・異常を入れる。
3. 外部サービス（AWS など）はモックする。テストで実際の AWS に接続しない。
4. API は契約ファイルと一致することをテストで確かめる。
5. `make test` と `make lint` を通す。

最後に `/open-pr $ARGUMENTS` の手順で PR を出す。作業中は、受け入れ条件のチェックリストと進み具合を短く報告する。
