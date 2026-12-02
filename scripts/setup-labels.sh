#!/usr/bin/env bash
# 工程管理用のラベルを作成・更新する。リポジトリを作ったら一度だけ実行する。
# 使い方: scripts/setup-labels.sh [owner/repo]
set -euo pipefail

repo="${1:-}"
repo_opt=()
if [ -n "$repo" ]; then repo_opt=(--repo "$repo"); fi

create() {
  gh label create "$1" --color "$2" --description "$3" --force "${repo_opt[@]}"
}

create ready        "0E8A16" "着手可（司令塔が付ける）"
create in-progress  "FBCA04" "作業中（Claude Code）"
create review       "1D76DB" "司令塔のレビュー待ち"
create needs-human  "D93F0B" "本人の判断待ち"
create done         "5319E7" "完了（マージ後）"
create spec         "0052CC" "仕様PR・仕様更新PR（マージで spec-N のタグが付く）"
create change-request       "C5DEF5" "変更要求（凍結した仕様の変更）"
create "仮実装"              "BFD4F2" "仮実装の解消"
create process-improvement  "EDEDED" "プロセスの改善案（G4でまとめて扱う）"
create feedback            "0075CA" "外部からのフィードバック（司令塔が週次で仕分け）"
