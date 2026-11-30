---
description: Issue を1件、受け入れ条件どおりに実装する（工程4〜5）
argument-hint: <Issue番号>
---

Issue #$ARGUMENTS を実装してください。手順は次のとおりです。

1. `gh issue view $ARGUMENTS` で Issue を読む。ラベルが `ready` でなければ止まって理由を報告する。
2. ラベルを `in-progress` に付け替える：`gh issue edit $ARGUMENTS --remove-label ready --add-label in-progress`
3. Issue の「参照する設計」に書かれた `docs/` を読む。CLAUDE.md と `docs/process/flow.md` のルールに従う。
4. ブランチ `feat/$ARGUMENTS-<短い説明>` を作る。
5. 受け入れ条件を1つずつ満たすように実装する。設計上の判断をしたら `docs/adr/` に ADR を追加する。
6. 受け入れ条件ごとにテストを書く（`/write-tests` の観点）。`make test` と `make lint` を通す。
7. 要件や設計を変えないと満たせない受け入れ条件があれば、実装を止め、Issue にコメントして `needs-human` を付ける。
8. 最後に `/open-pr` の手順で PR を出す。

実装中は、受け入れ条件のチェックリストと進み具合を短く報告してください。
