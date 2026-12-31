# quiet-md-patched

给 [Quiet](https://github.com/s1dashu/quiet-md) 官方版本套上自己的补丁，自动打成 Mac 安装包（Apple 芯片，macOS 13 以上）。个人自用，不是官方项目。

这里只公开补丁和打包流程，不提供安装包：「Quiet」名称、应用图标和 Nucleo 图标不在 MIT 许可内，所以打好的包存为草稿发布，只有仓库主人看得到，请不要点「Publish release」。补丁里引用的官方代码按 MIT 许可，见 `LICENSE-quiet-md`。

## 补丁

- `0001-code-block.patch`：代码块不再显示标题栏和「请输入代码块名称」，上下留白收紧，点进代码后工具栏才出现在块内右上角，指针移上去边框不变。
- `0002-guides.optional.patch`：内置指南里对应的说明。套不上时跳过，不影响出包。
- `0003-theme-css.patch`：打开官方隐藏的「设置 › 外观 › 主题 CSS」，可以复制、编辑、恢复主题。官方放开后删掉这份即可。
- `0004-unsplash.patch`：选封面时多一个 Unsplash 标签页，可以搜索图片作封面；在「设置 › 网络与隐私 › Unsplash」填写 Access Key。搜索结果保留一天，缩略图也有缓存。
- `BASE`：补丁所基于的官方版本。

## 流程

每天检查一次官方最新版（`.github/workflows/build.yml`）：试套补丁 → clippy 和单元测试 → 打包、自检 → 存为 Releases 里的草稿，并建同名标签。版本名是 `官方标签-p补丁哈希`，同一组合只打一次。任何一步失败都不发布，并开一个 issue。仓库 60 天没有动静时，GitHub 会停掉公开仓库的定时运行，到 Actions 页面重新启用即可。

马上打包：`gh workflow run build.yml -R donutnomad/quiet-md-patched`，加 `-f tag=v0.2.19` 指定版本。

## 安装

登录后下载 Releases 里标着 Draft 的 DMG，退出旧版，把 Quiet 拖进「应用程序」并替换。没有苹果公证，被拦下时到「系统设置 › 隐私与安全性」点「仍要打开」。这个版本不会自动更新，也不能用 Google 登录。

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
