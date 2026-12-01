#!/usr/bin/env bash
# Claude Code の PreToolUse フック。
# - main への push と PR のマージを止める（マージは本人だけが行う）
# - git commit の前に make test を走らせ、失敗したらコミットを止める
# 終了コード 2 でツールの実行をブロックし、標準エラーの内容が Claude Code に返る。

input="$(cat)"

# tool_input.command を取り出す（jq がなくても動くよう python3 を使う）
cmd="$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)"

if printf '%s' "$cmd" | grep -Eq 'git[[:space:]]+push([[:space:]].*)?[[:space:]](origin[[:space:]]+)?(HEAD:)?main([[:space:]]|$)'; then
  echo "ブロック: main への push は禁止です。ブランチを push して PR を出してください。" >&2
  exit 2
fi

if printf '%s' "$cmd" | grep -Eq 'gh[[:space:]]+pr[[:space:]]+merge'; then
  echo "ブロック: PR のマージは本人だけが行います。" >&2
  exit 2
fi

if printf '%s' "$cmd" | grep -Eq 'git[[:space:]]+commit'; then
  if ! (cd "${CLAUDE_PROJECT_DIR:-.}" && make test >/tmp/claude-precommit-test.log 2>&1); then
    echo "ブロック: make test が失敗しました。テストを直してからコミットしてください。" >&2
    tail -n 40 /tmp/claude-precommit-test.log >&2
    exit 2
  fi
fi

exit 0
