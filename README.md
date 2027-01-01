# quiet-md-patched

给 [Quiet](https://github.com/s1dashu/quiet-md) 官方版本套上自己的补丁，自动打成 Mac 安装包（Apple 芯片，macOS 13 以上）。个人自用，不是官方项目。

补丁里引用的官方代码按 MIT 许可，见 `LICENSE-quiet-md`。「Quiet」名称、应用图标和 Nucleo 图标不在 MIT 许可内，权利归各自所有者。

## 补丁

- `0001-code-block.patch`：代码块不再显示标题栏和「请输入代码块名称」，上下留白收紧，点进代码后工具栏才出现在块内右上角，指针移上去边框不变。
- `0002-guides.optional.patch`：内置指南里对应的说明。套不上时跳过，不影响出包。
- `0003-theme-css.patch`：打开官方隐藏的「设置 › 外观 › 主题 CSS」，可以复制、编辑、恢复主题。官方放开后删掉这份即可。
- `0004-unsplash.patch`：选封面时多一个 Unsplash 标签页，可以搜索图片作封面；在「设置 › 网络与隐私 › Unsplash」填写 Access Key。搜索结果保留一天，缩略图也有缓存。
- `0005-self-update.patch`：应用内更新改从本仓库的 Releases 下载，不再指向官方；「关于」里的版本多一个序号，如 0.2.19.12。
- `0006-web-video.patch`：笔记里播放网页视频（YouTube、哔哩哔哩、腾讯视频、Vimeo）。在空行粘贴视频链接，先是普通链接，下面弹出「粘贴为」菜单，选「视频」；也可以输入「/网页视频」。文件里存成 `<iframe url="…"/>`，官方版打开不会丢。
- `0007-field-drag.patch`：在输入框里拖动选择文字，拖出边缘后继续选，长网址会跟着滚动。
- `0008-x-post.patch`：把 X（推特）的帖子存进笔记。在空行粘贴帖子链接，选「帖子」；也可以输入「/X 帖子」，或在链接的更多菜单里选「转为帖子」。正文、图片、视频（720p）和引用的帖子都存到本地。帖子显示成一张卡片，点进去可以在右上角切换「全部显示」和「精简显示」，点 𝕏 打开原帖。文件里用的是高亮块、分栏等普通内容，官方版也能打开。内容通过 [FxEmbed](https://github.com/FxEmbed/FxEmbed) 的接口获取，选了「帖子」才会联网。
- `0009-picture-preload.patch`：快速滚动时图片不再晚出现。页面上下附近的图片提前加载，屏幕外的图片缓存从 64 MB 加到 256 MB，保留 5 分钟。
- `0010-web-link.patch`：粘贴网址后可以选择样式：URL（普通链接）、提及（网站图标加网页标题，写在文字里）、书签（带标题、简介和图片的卡片）。之后可以互相转换。选了提及或书签才会读取那个网页，图片存在笔记旁边。
- `BASE`：补丁所基于的官方版本。

## 流程

每小时检查一次官方最新版（`.github/workflows/build.yml`）：试套补丁 → 同时跑测试（clippy、单元测试）和打包、自检 → 都通过才发布到 Releases。版本名是 `官方标签-p补丁哈希`，同一组合只打一次。任何一步失败都不发布，并开一个 issue。仓库 60 天没有动静时，GitHub 会停掉公开仓库的定时运行，到 Actions 页面重新启用即可。

马上打包：`gh workflow run build.yml -R donutnomad/quiet-md-patched`，加 `-f tag=v0.2.19` 指定版本。

## 安装

下载 Releases 里的 DMG，退出旧版，把 Quiet 拖进「应用程序」并替换。没有苹果公证，被拦下时到「系统设置 › 隐私与安全性」点「仍要打开」。不能用 Google 登录。

第一次手动装好后，应用会自己更新：有新版本时后台下载，窗口顶部出现绿色箭头，点一下重启即可。

更新包用 Secrets 里的 `QUIET_UPDATE_KEY` 签名，应用用 `update-key.pub` 验证。换密钥：`minisign -G -E -W -p update-key.pub -s update.key`，提交新的公钥，再 `gh secret set QUIET_UPDATE_KEY < update.key`；已装的版本不认新密钥，要手动装一次。

## 更新补丁

```sh
./apply.sh <新标签> /tmp/quiet     # 看哪里冲突
# 每份补丁在 /tmp/quiet 里是一个提交，提交名就是补丁文件名。停在冲突的那份时，解决冲突后提交，再套后面的：
git -C /tmp/quiet add -A && git -C /tmp/quiet commit -m <补丁文件名>
git -C /tmp/quiet apply --3way "$PWD/patches/<下一份>"   # 没有冲突也要像上面那样提交
# 全部套完后重新生成：
for c in $(git -C /tmp/quiet rev-list --reverse <新标签>..HEAD); do
  git -C /tmp/quiet show --format= --binary --full-index "$c" > "patches/$(git -C /tmp/quiet log -1 --format=%s "$c")"
done
echo <新标签> > patches/BASE
```
