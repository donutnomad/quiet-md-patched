# quiet-md-patched

给 [Quiet](https://github.com/s1dashu/quiet-md) 官方版本套上自己的补丁，自动打成 Mac 安装包（Apple 芯片，macOS 13 以上）。仅供自用，请保持私有：「Quiet」名称、应用图标和 Nucleo 图标不在 MIT 许可内。

## 补丁

- `0001-code-block.patch`：代码块不再显示标题栏和「请输入代码块名称」，上下留白收紧，点进代码后工具栏才出现在块内右上角，指针移上去边框不变。
- `0002-guides.optional.patch`：内置指南里对应的说明。套不上时跳过，不影响出包。
- `0003-theme-css.patch`：打开官方隐藏的「设置 › 外观 › 主题 CSS」，可以复制、编辑、恢复主题。官方放开后删掉这份即可。
- `BASE`：补丁所基于的官方版本。

## 流程

每天检查一次官方最新版（`.github/workflows/build.yml`）：试套补丁 → clippy 和单元测试 → 打包、自检 → 发布到 Releases。版本名是 `官方标签-p补丁哈希`，同一组合只打一次。任何一步失败都不发布，并开一个 issue。

马上打包：`gh workflow run build.yml -R donutnomad/quiet-md-patched`，加 `-f tag=v0.2.19` 指定版本。

## 安装

下载 Releases 里的 DMG，退出旧版，把 Quiet 拖进「应用程序」并替换。没有苹果公证，被拦下时到「系统设置 › 隐私与安全性」点「仍要打开」。这个版本不会自动更新，也不能用 Google 登录。

## 更新补丁

```sh
./apply.sh <新标签> /tmp/quiet     # 看哪里冲突
# 在 /tmp/quiet 里解决冲突后，把还没轮到的补丁也套上：
git -C /tmp/quiet add -A && git -C /tmp/quiet apply --3way "$PWD/patches/<补丁>"
# 再重新生成：
git -C /tmp/quiet diff --binary --full-index <新标签> -- src ':!src/settings.rs' > patches/0001-code-block.patch
git -C /tmp/quiet diff --binary --full-index <新标签> -- src/settings.rs > patches/0003-theme-css.patch
git -C /tmp/quiet diff --binary --full-index <新标签> -- shared-mock > patches/0002-guides.optional.patch
echo <新标签> > patches/BASE
```
