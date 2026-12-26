#!/usr/bin/env bash
# 找出誤傳的 Claude 規則檔，從目前分支移除並記下檔名。
# 找到檔案時輸出 found=true（給 GitHub Actions 用）。
set -euo pipefail
list="${RUNNER_TEMP:-/tmp}/claude-files.txt"
git -c core.quotepath=false ls-files | grep -iE '(^|/)(claude(\.local)?\.md|agents\.md)$|(^|/)\.claude/' > "$list" || true
if [ ! -s "$list" ]; then
  echo "沒有 Claude 規則檔，通過。"
  echo "found=false" >> "${GITHUB_OUTPUT:-/dev/null}"
  exit 0
fi
echo "發現 Claude 規則檔，移除："
cat "$list"
while IFS= read -r f; do git rm -q --cached -- "$f"; done < "$list"
echo "found=true" >> "${GITHUB_OUTPUT:-/dev/null}"
