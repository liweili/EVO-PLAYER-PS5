# 汉化方案迁移说明（旧 → 新）

本目录是早期汉化仓库 [liweili/EVO-PLAYER-zh-CN](https://github.com/liweili/EVO-PLAYER-zh-CN) 的**历史归档**，
通过 `git subtree add --prefix=zh-cn-legacy` 并入本项目，完整保留原有 10 个提交历史。
**这里的内容不再维护**，仅作资料留存与追溯。

## 现行方案（v0.14.5-zhCN）

- 源码级国际化：`projects/evoplayer/i18n-zh/`（1236 条词表、`evo_tr()` 翻译层、运行时 TSV 覆盖）
- 内嵌中文字体：`assets/fonts/MiSans-Regular.ttf`（MiSans 常规 400 字重），构建时自动打进 RML bundle
- 交付形态：**单个 `PPSA99039.ffpfsc`**（PS5 / PS5 Pro 通用），另有文件夹版 zip 与 pkg 安装包，无需额外传字体、无需装语言包
- 官方发布页：<https://github.com/liweili/EVO-PLAYER-PS5/releases/tag/v0.14.5-zhCN>
  （单文件镜像 / 同内容 `-pro` 别名 / 文件夹版 zip / pkg 安装包 / SHA256SUMS）
- CI 由 tag `v0.14.5-zhCN` 触发，固定工具链 LLVM18 + PS5 SDK v0.42 + FFmpeg 7.1.1

## 旧方案的局限

旧方案基于**文件夹版 + `eboot.bin` 等长二进制替换**：中文 UTF-8 每字 3 字节，
短词与长句塞不进英文原槽位，v0.13.7 上 1094 条词表仅能替换 546 处 / 513 条，
约半数保持英文；且文件夹版必须另外上传 `NotoSansSC-Regular.otf`，否则界面全是 `?`。
v0.14.0 的等长替换尝试还出现过通用词误替换导致的乱码，经三次修复后仍未彻底解决。
源码级重编译是新方案能全覆盖、且能随上游版本演进的根本原因。

## 词表继承关系

| 项 | 数量 |
| --- | --- |
| 旧仓库 `i18n-zh/lang/zh-CN.tsv` | 1185 条 |
| 新项目 `projects/evoplayer/i18n-zh/lang/zh-CN.tsv` | 1220 条 |
| 共有且译文完全一致 | 1184 条 |
| 仅新项目有（v0.14.0 新增词条） | 36 条 |
| 仅旧仓库有 | 1 条（拆分半句 `Start the jailbreak payload (Lapy JB or etaHEN), `，新方案已合并为完整句） |

即旧词表的全部成果已被新方案**逐条继承**，没有丢失译文。

## 历史发布资产

旧仓库的 3 个 Release（v0.13.0 / v0.13.5 / v0.13.7，含打过补丁的文件夹版 zip、
单独 `eboot.bin` 与字体 zip）仍保留在原仓库：
<https://github.com/liweili/EVO-PLAYER-zh-CN/releases>

这些资产对应上游 v0.13.x，**不适用于 v0.14.0**。新装或升级请一律使用上面的 v0.14.0-zhCN Release。

## 归档内容索引

| 路径 | 说明 |
| --- | --- |
| `README.md` | 旧方案完整使用说明（文件夹集成 / eboot 等长替换） |
| `docs/中文使用手册.md` | 播放器功能中文说明，仍具参考价值 |
| `docs/术语表.md` | 中英术语对照，新词表沿用其译法约定 |
| `docs/集成说明.md`、`docs/README.zh-CN.md` | 旧方案编译集成文档 |
| `i18n-zh/` | 旧版翻译层源码与词表（新方案已演进至 `projects/evoplayer/i18n-zh/`） |
| `tools/patch_eboot.py` 等 | 等长替换、词表生成、补丁应用脚本 |
| `patches/` | 旧版补丁 diff 与替换/遗漏报告 |
