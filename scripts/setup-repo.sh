#!/usr/bin/env bash
# テーマ用リポジトリの初期設定（ラベルと Actions の変数）。
#
#   scripts/setup-repo.sh          … 足りないものを入れる（ラベルを作り、変数をテンプレートからコピーする）
#   scripts/setup-repo.sh --check  … 確かめるだけ。そろっていれば終了コード 0、足りなければ一覧を出して終了コード 3
#                                   （それ以外の終了コードは「チェック自体が失敗した」＝ gh のエラーなど）
#
# Claude Code の起動時のフック（.claude/hooks/session-start.sh）が --check を実行し、
# 足りなければ Claude Code がこのスクリプトを実行する。手で実行してもよい。
#
# - 変数の値（ロールの ARN にはアカウント ID が入る）は画面に出さない
# - シークレットは GitHub の仕様で値を読み出せないため、このスクリプトでは扱わない
#   （L3 で使う CLAUDE_CODE_OAUTH_TOKEN は Organization のシークレットで共有する予定）
# - 必要なもの：GitHub CLI（gh）でログイン済みで、リポジトリの管理者であること
set -euo pipefail

TEMPLATE_REPO="${TEMPLATE_REPO:-ryota-mac-1997/portfolio-template}"
VARIABLES=(AWS_DEPLOY_ROLE_ARN AWS_REGION)
mode="${1:-apply}"

cd "$(dirname "$0")/.."
repo="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"

# テンプレート自身では何もしない（変数はテンプレートが正本）
if [ "$repo" = "$TEMPLATE_REPO" ]; then
  [ "$mode" = "--check" ] || echo "テンプレート自身のため、何もしません。"
  exit 0
fi

# setup-labels.sh に書かれたラベル名の一覧
labels_wanted() {
  sed -n 's/^create[[:space:]]\{1,\}"\{0,1\}\([^" ]*\)"\{0,1\}[[:space:]].*/\1/p' scripts/setup-labels.sh
}

missing=()

have_labels="$(gh label list --repo "$repo" --limit 200 --json name --jq '.[].name')"
while IFS= read -r name; do
  [ -z "$name" ] && continue
  grep -Fxq "$name" <<<"$have_labels" || missing+=("ラベル:$name")
done < <(labels_wanted)

have_vars="$(gh variable list --repo "$repo" --json name --jq '.[].name')"
for v in "${VARIABLES[@]}"; do
  grep -Fxq "$v" <<<"$have_vars" || missing+=("変数:$v")
done

if [ "$mode" = "--check" ]; then
  if [ "${#missing[@]}" -eq 0 ]; then exit 0; fi
  printf '%s\n' "${missing[@]}"
  exit 3
fi

if [ "${#missing[@]}" -eq 0 ]; then
  echo "初期設定はそろっています（$repo）。"
  exit 0
fi

# ラベル：1つでも足りなければ setup-labels.sh を流す（既存のものは --force で上書き）
if printf '%s\n' "${missing[@]}" | grep -q '^ラベル:'; then
  scripts/setup-labels.sh "$repo" >/dev/null
  echo "ラベルを作成しました。"
fi

# 変数：テンプレートから値をコピーする（値は表示しない）
for item in "${missing[@]}"; do
  case "$item" in
    変数:*)
      v="${item#変数:}"
      if value="$(gh variable get "$v" --repo "$TEMPLATE_REPO" 2>/dev/null)" && [ -n "$value" ]; then
        gh variable set "$v" --repo "$repo" --body "$value" >/dev/null
        echo "変数 $v をテンプレートからコピーしました。"
      else
        echo "変数 $v がテンプレートにありません。docs/setup/aws-bootstrap.md の手順で設定してください。" >&2
        exit 1
      fi
      ;;
  esac
done

echo "初期設定が完了しました（$repo）。"
