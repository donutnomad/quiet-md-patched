#!/bin/bash
# publish.sh <目录>：给更新包签名，和安装包、更新信息一起发布到 Releases。目录里是打包那一步交来的文件。
# 环境变量：NAME 发布名，TAG 官方标签，VERSION 带序号的版本（0.2.19.12），GH_REPO，QUIET_UPDATE_KEY minisign 私钥文件的内容。
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); cd "${1:?用法：publish.sh <目录>}"
dmg=quiet-md-$VERSION-macos-arm64.dmg zip=quiet-md-$VERSION-macos-arm64.zip
shasum -a 256 -c SHA256SUMS
key=$(mktemp); trap 'rm -f "$key"' EXIT
printf '%s\n' "${QUIET_UPDATE_KEY:?没有设置签名私钥}" > "$key"
# 签名里写明文件名：应用只认名字、版本都对得上的包，旧包冒充不了新版本。
minisign -S -s "$key" -m "$zip" -x "$zip.minisig" -t "$zip" > /dev/null
minisign -V -q -p "$here/update-key.pub" -m "$zip" -x "$zip.minisig"
jq -n --arg version "$VERSION" --arg url "https://github.com/$GH_REPO/releases/download/$NAME/$zip" \
  --argjson size "$(wc -c < "$zip")" --rawfile signature "$zip.minisig" '$ARGS.named' > update-macos-arm64.json
# 应用从「最新发布」读更新信息；补打旧版本时不能把它顶掉。
latest=false; [ "$(gh api repos/s1dashu/quiet-md/releases/latest --jq .tag_name)" = "$TAG" ] && latest=true
# 不指定提交（--target）：运行期间改过流程文件的话，GitHub 不让这里的令牌给旧提交建标签。
gh release create "$NAME" "$dmg" "$dmg.sha256" "$zip" update-macos-arm64.json --title "$NAME" --latest=$latest \
  --notes "官方 [$TAG](https://github.com/s1dashu/quiet-md/releases/tag/$TAG) 加本仓库的补丁（${GITHUB_SHA:0:7}），应用内显示为 $VERSION。Apple 芯片，未公证。第一次安装下载 DMG；之后应用会自己更新，zip 和 json 是给它用的。"
