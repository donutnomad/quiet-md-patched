#!/bin/bash
# apply.sh <官方标签> <空目录>：取官方源码，依次套用 patches/ 里的补丁。
# *.optional.patch 套不上就跳过；其他补丁套不上就报错退出。
set -euo pipefail
tag=${1:?用法：apply.sh <标签> <目录>} dir=${2:?用法：apply.sh <标签> <目录>}
here=$(cd "$(dirname "$0")" && pwd)
base=$(cat "$here/patches/BASE")
git init -q "$dir"; cd "$dir"
git remote add origin https://github.com/s1dashu/quiet-md
# BASE 是补丁所基于的版本：有了它，上游改过附近的代码时也能三方合并。
refs=("refs/tags/$tag:refs/tags/$tag"); [ "$base" = "$tag" ] || refs+=("refs/tags/$base:refs/tags/$base")
git fetch -q --depth 1 origin "${refs[@]}"
git checkout -q --detach "$tag"
for p in "$here"/patches/*.patch; do
  name=$(basename "$p")
  if git apply --3way "$p"; then
    git -c user.name=quiet-md-patched -c user.email=patched@localhost -c commit.gpgsign=false commit -q --no-verify -m "$name"
    echo "已套用 $name"
  elif [[ $name == *.optional.patch ]]; then
    git reset -q --hard; echo "::warning::$name 有冲突，已跳过"
  else
    git --no-pager diff --name-only --diff-filter=U; echo "::error::$name 套不上 $tag"; exit 1
  fi
done
