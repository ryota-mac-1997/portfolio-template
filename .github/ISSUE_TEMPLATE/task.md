---
name: （内部用）タスク：司令塔 → Claude Code
about: 実装タスク。1件＝1日以内の大きさにする
title: "[task] "
labels: ""
---

## 目的
<!-- 何のための作業か（1〜2行） -->

## 受け入れ条件
<!-- spec の受け入れ条件ID（F-xx）とひもづける。テスト可能な文で -->
- [ ] F-xx：

## 参照する設計
- `docs/spec.md`：
- `docs/design.md`：
- `contracts/`：

## 制約
- AWS無料プランの範囲（NAT Gateway・常時起動EC2・ALBは使わない）
- spec・design・contracts は変えない
- 

## 依存する Issue
- なし

## 完了の定義
- [ ] 受け入れ条件ごとのテストがあり、`make test`・`make lint` が通る
- [ ] 契約ファイルと一致している
- [ ] G2 セルフチェック票を付けて PR を出し、`review` にした
