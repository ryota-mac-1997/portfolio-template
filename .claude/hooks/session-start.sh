#!/usr/bin/env bash
# Claude Code の SessionStart フック。
# リポジトリの初期設定（ラベルと Actions の変数）がそろっているかを確かめ、
# 足りなければ Claude Code に「scripts/setup-repo.sh を実行する」ことを伝える。
# ここでは書き込みをしない（設定を変える操作は、Claude Code の確認を通して行う）。
# 標準出力の内容は、セッションの最初に Claude Code の文脈に入る。

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

# gh が無い・ログインしていない・ネットワークがないときは、何も言わずに終わる（作業を止めない）
command -v gh >/dev/null 2>&1 || exit 0
gh auth status >/dev/null 2>&1 || exit 0

if out="$(timeout 20 scripts/setup-repo.sh --check 2>/dev/null)"; then
  exit 0
fi
[ -z "$out" ] && exit 0

echo "【初期設定が未完了】このリポジトリには、次の設定が足りません："
printf '%s\n' "$out" | sed 's/^/- /'
echo "作業を始める前に \`scripts/setup-repo.sh\` を実行して、本人にその結果を伝えてください（変数はテンプレートからコピーされ、値は表示されません）。"
exit 0
