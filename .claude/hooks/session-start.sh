#!/usr/bin/env bash
# Claude Code の SessionStart フック。
# リポジトリの初期設定（ラベルと Actions の変数）がそろっているかを確かめ、
# 足りなければ Claude Code に「scripts/setup-repo.sh を実行する」ことを伝える。
# ここでは書き込みをしない（設定を変える操作は、Claude Code の確認を通して行う）。
# 標準出力の内容は、セッションの最初に Claude Code の文脈に入る。
# macOS（timeout コマンドが無い）と Linux の両方で動くようにしている。

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

# gh が無い・ログインしていないときは、チェックできないことを1行だけ伝える（作業は止めない）
if ! command -v gh >/dev/null 2>&1 || ! gh auth status >/dev/null 2>&1; then
  echo "【初期設定のチェックを省略】GitHub CLI（gh）が無いか未ログインのため、初期設定を確かめられませんでした。必要なら本人に \`gh auth login\` を案内してください。"
  exit 0
fi

# timeout（Linux）か gtimeout（Homebrew の coreutils）があれば20秒で打ち切る。無ければそのまま実行する
run_check() {
  if command -v timeout >/dev/null 2>&1; then
    timeout 20 "$@"
  elif command -v gtimeout >/dev/null 2>&1; then
    gtimeout 20 "$@"
  else
    "$@"
  fi
}

out="$(run_check scripts/setup-repo.sh --check 2>/dev/null)"
code=$?

case "$code" in
  0)
    exit 0
    ;;
  3)
    echo "【初期設定が未完了】このリポジトリには、次の設定が足りません："
    printf '%s\n' "$out" | sed 's/^/- /'
    echo "作業を始める前に \`scripts/setup-repo.sh\` を実行して、本人にその結果を伝えてください（変数はテンプレートからコピーされ、値は表示されません）。"
    ;;
  *)
    echo "【初期設定のチェックに失敗】\`scripts/setup-repo.sh --check\` が終了コード ${code} で終わりました。作業を始める前に、このコマンドを実行して原因を確かめ、本人に伝えてください。"
    ;;
esac
exit 0
