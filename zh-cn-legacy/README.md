# EVO Player 简体中文补丁

> **⚠️ 本目录为历史归档，已停止维护。**
> 现行方案是源码级 i18n + 内嵌中文字体的单文件 `.ffpfsc`（v0.14.0-zhCN），
> 已真机验证并正式发布：<https://github.com/liweili/EVO-PLAYER-PS5/releases/tag/v0.14.0-zhCN>
> 新旧方案差异、词表继承关系与归档内容索引见 [MIGRATION.md](MIGRATION.md)。
> 下文全部是 v0.13.x 文件夹版 / `eboot.bin` 等长替换时代的说明，仅供参考。

给 [EVO-PLAYER-PS5](https://github.com/sainsaji/EVO-PLAYER-PS5)（PS5 越狱主机原生媒体播放器）做的简体中文化补丁：**一个 `i18n-zh/` 文件夹，拷进源码树、加一行 include，重新编译就是中文界面。**

> 官方的 `PPSA99039.ffpfsc` 是编译好的只读镜像，文本常量已经固化在二进制里，**没法对安装包打补丁**。中文界面必须带着本补丁重新编译一次——本仓库提供的就是这次编译所需的全部材料。

## 直接下载（Releases）

不想自己跑脚本？[Releases](https://github.com/liweili/EVO-PLAYER-zh-CN/releases/tag/v0.13.7-zhCN) 里有打好补丁的文件夹版（基于上游 **v0.13.7**）：

| 资产 | 用途 |
| --- | --- |
| `EVOPlayer-v0.13.7-PPSA99039-zhCN.zip`（27.8 MB） | 完整文件夹，解压出 `PPSA99039`，覆盖到主机 `/data/homebrew/` |
| `eboot.bin`（49.4 MB） | 已经有这个文件夹的人，只替换同名文件，`assets` / `sce_module` / `sce_sys` 不用动 |
| `NotoSansSC-Regular-otf.zip`（6 MB） | 中文字体，**不放这个界面全是 `?`**，见下面「中文字体」 |

替换前先退出正在运行的 EVO。原版 `eboot.bin` 自己留一份，要还原就换回去。

## 文件夹模式集成

### 一条命令（推荐）

```bash
git clone https://github.com/sainsaji/EVO-PLAYER-PS5
cd EVO-PLAYER-PS5
python <这个仓库>/tools/install.py --root . --apply
./scripts/package-app.sh --ffpfsc
```

`install.py` 会做三件事：拷 `i18n-zh/` 到源码根目录、在 `projects/evoplayer/Makefile` 里插入 `include i18n-zh/i18n-zh.mk`、把界面英文字面量包成 `evo_tr("…")`。不加 `--apply` 时全部只预演，不落盘。

### 手动三步（等价）

1. **拷文件夹**：把整个 `i18n-zh/` 放到 EVO 源码根目录，和 `projects/` 同级。

   ```
   EVO-PLAYER-PS5/
   ├── projects/evoplayer/Makefile
   └── i18n-zh/            <- 拷到这里
       ├── i18n-zh.mk
       ├── include/evo_i18n.h
       ├── src/evo_i18n.c
       ├── src/evo_i18n_table.inc
       └── lang/zh-CN.tsv
   ```

2. **加一行 include**：编辑 `projects/evoplayer/Makefile`，在 `C_SRCS := $(PP_SRCS) $(UI_SRCS) $(MEDIA_SRCS) $(ADDON_SRCS)` 这行**之后**、`C_OBJS := $(C_SRCS:.c=.o)` **之前**插入：

   ```make
   include i18n-zh/i18n-zh.mk
   ```

   位置不能错：`i18n-zh.mk` 会把 `i18n-zh/src/evo_i18n.c` 追加进 `C_SRCS` 并加 `-Ii18n-zh/include`，而 `C_OBJS` 是由 `C_SRCS` 推导出来的——插晚了 `evo_i18n.o` 不会进链接，报未定义符号 `evo_tr`。

3. **包裹界面文案并打包**：

   ```bash
   python <这个仓库>/tools/apply_zh_patch.py --root . \
          --tsv i18n-zh/lang/zh-CN.tsv --apply
   ./scripts/package-app.sh --ffpfsc
   ```

   产物 `PPSA99039.ffpfsc` 装到主机 `/data/homebrew/`，先退出正在运行的 EVO，再从 **Games** 行启动。

> 不要直接 `make`。EVO 的 Makefile 只产出 ELF，`.ffpfsc` 要由仓库根目录的 `scripts/package-app.sh --ffpfsc` 生成。

## 已经装了发布版？直接改 eboot.bin

如果主机上跑的是编译好的文件夹版（`eboot.bin` + `assets` + `sce_module` + `sce_sys`），**不用重编译**——`eboot.bin` 里的界面文案是明文字符串，可以原地等长替换：

```bash
python tools/patch_eboot.py --eboot <发布版目录或 eboot.bin> --tsv i18n-zh/lang/zh-CN.tsv --apply
```

脚本只替换“整段可打印字节恰好等于词表某条英文”的位置（所以 `AUTO` 不会误伤到 `AUTOMATIC`），中文后面用空格补齐，**文件长度与所有偏移都不变**，并自动备份成 `eboot.bin.bak`。

在 v0.13.7 发布版上实测：

| 项 | 结果 |
| --- | --- |
| 词表 | 1094 条（含 v0.13.7 新增 19 条紧凑译法） |
| 实际替换 | **546 处 / 513 条** |
| 放不下（中文占 3 字节/字，短词与长句超长） | 510 条，保留英文 |
| 占位符不一致（会被拒绝替换） | 0 条 |
| 词表中未在新版出现（上游改写过文案） | 71 条 |
| 改动范围 | 10118 字节，文件头未动，长度 51842948 字节不变 |

（v0.13.0 上为 547 处 / 520 条；v0.13.5 为 529 处 / 499 条；v0.13.7 新增的内嵌浏览器短标签、YouTube 投屏提示同样受长度限制——`Browser` / `Tab` / `Close tab` / `Getting the video` / `Library filters` / `Network buffer` / `Album art` 等中文 UTF-8 每字 3 字节塞不进等长槽位，保持英文；要全覆盖只能带源码重新编译。）

还原：

```bash
copy /y eboot.bin.bak eboot.bin
```

限制：短标签（`PLAY`、`BACK`）和整句设置说明基本放不下，仍是英文——要全覆盖只能重新编译。中文能否显示还取决于主机字形，见下面的字体一节。


## 目录

| 路径 | 内容 |
| --- | --- |
| `i18n-zh/` | **要拷进源码树的文件夹**：翻译层源码 + Makefile 片段 + 词表 |
| `i18n-zh/include/evo_i18n.h` | 翻译入口（`evo_tr` / `evo_i18n_load` / `evo_i18n_enabled`） |
| `i18n-zh/src/evo_i18n.c` | 实现：FNV-1a 哈希索引 + 线性探测，纯 C11，内置表 + 运行时覆盖 |
| `i18n-zh/src/evo_i18n_table.inc` | 由 TSV 生成的 1171 条内置词表 |
| `i18n-zh/lang/zh-CN.tsv` | **1171 条**界面文案，`英文<TAB>中文`，`#` 开头为注释 |
| `i18n-zh/i18n-zh.mk` | Makefile 片段（`C_SRCS`、`CFLAGS`、`CXXFLAGS`） |
| `tools/install.py` | 一条命令完成拷文件夹 + 改 Makefile + 包裹 |
| `tools/apply_zh_patch.py` | 把界面字面量包成 `evo_tr("…")`，默认 dry-run |
| `tools/gen_table.py` | TSV → `evo_i18n_table.inc` |
| `tools/patch_eboot.py` | 直接改发布版 `eboot.bin`：明文字符串等长替换，不用重编译 |
| `patches/zh_patch.diff` | 在 v0.13.0 的 34 文件源码镜像上生成的统一 diff（575 处 / 24 文件） |
| `patches/zh_patch_report.txt` | 每个文件的包裹数量 |
| `patches/eboot_patch_report.txt` | 发布版二进制替换的明细（v0.13.7：含仍保留英文的 510 条清单 + 上游改写的 71 条） |
| `patches/miss_report.txt` | 命中词表但没自动包裹的位置（`文件:行号: 文案`），供人工复核 |
| `docs/集成说明.md` | 编译侧的完整说明：接入、再生成词表、运行时覆盖、回滚、自检清单 |
| `docs/中文使用手册.md` | 装好中文版之后怎么看：安装、导航、按键速查、六大设置分组、CJK 字体、FAQ |
| `docs/术语表.md` | 统一译法：按键名、界面、播放、影视源、设置分组标题、保留原文的品牌词、占位符规则 |
| `docs/README.zh-CN.md` | 上游 README 的完整中译（v0.13.0 更新说明、安装、编码支持、按键表、构建） |

## 效果与验证

- **词表**：1327 条原始候选 → 剔除 156 条噪声（类名、JSON 键、HTTP 头、日志、语言代码）→ **1171 条**真实界面文案。4 批并行翻译后校验：英文列逐字符一致、占位符集合一致、合并去重 0 冲突。
- **包裹**：`575 处 / 24 个文件`。逐文件复查：注释内误包 0、引号失衡 0、词表未命中 0、比较/日志误包 0。`"POST"`、`"DELETE"`、`"TimeUpdate"`、`"Transcode"` 这类协议值全部未被包裹。
- **翻译层**：内置表 + `/data/evoplayer/lang/zh-CN.tsv` 运行时覆盖；查不到就原样返回英文，不会出现空白或崩溃。
- **集成自测**：在干净源码镜像上跑 `tools/install.py --apply`，得 575 处、Makefile 插入位置正确、`evo_i18n.o` 进 `C_SRCS`。

## 覆盖范围

- **已覆盖**：导航栏、主页、文件浏览器、播放 OSD、各选择器、设置六大分组、影视源（Emby / Jellyfin / Plex / Stremio / Nuvio / IPTV）、关于与诊断、对话框与提示。
- **部分覆盖**：`addons/` 协议层中少量用户可见提示保持英文（该目录里 API 枚举值太多，自动包裹不安全）。
- **未覆盖**：`ui_rml/`（61 MB 内嵌 RmlUi 旧界面资源包）。只有把 `/mnt/usb0/evo_no_hui` 放上去切回旧界面时才可见。

补齐手段：按 `miss_report.txt` 手工包 `evo_tr()`；或者不改代码，直接把补充译文写进主机 `/data/evoplayer/lang/zh-CN.tsv`，改完重启 EVO 即生效。

## 中文字体（不做就是满屏 `?`）

EVO 自带的界面字体只带拉丁字形，掉到一个没有字形的汉字时不是画方块，而是**画一个 `?`**——所以看到 `??` 就是缺字体，不是编码坏了。

中文走一条单独的渲染通道：程序每秒探测一次 `/data/evoplayer/fonts/`，只有找到**这个文件名**才启用 FreeType + HarfBuzz 的 CJK 合成与 SDF 图集：

```
/data/evoplayer/fonts/NotoSansSC-Regular.otf
```

文件名硬编码在 `evo_hui_complex.cpp` 的 `kFaces` 表里，**不能改名、不能带别的后缀**（`NotoSansSC-Regular.ttf`、`SourceHanSans.otf` 都不认）。字体内容本身随意：`NotoSansSC-Regular.otf` 这个名字配一个 TTF 文件也能加载，FreeType 按文件内容识别格式。

做法：下载 [Releases](https://github.com/liweili/EVO-PLAYER-zh-CN/releases/tag/v0.13.7-zhCN) 里的 `NotoSansSC-Regular-otf.zip`，解压出 `NotoSansSC-Regular.otf`，FTP 传到主机 `/data/evoplayer/fonts/`（目录不存在就自己建），重启 EVO。探测是每秒重试一次的，理论上放进去几秒就生效，但重启最稳。

这套文件名同样有日文 `NotoSansJP-Regular.otf` 与韩文 `NotoSansKR-Regular.otf`，放哪个启用哪个。字体按 OFL 许可分发，许可全文见 zip 里的 `OFL.txt`。

## 许可与致谢

- 补丁与文档按 **GPL-3.0-or-later** 发布，与上游保持一致；上游基于 ProsperoPlayer。
- 上游作者：[sainsaji/EVO-PLAYER-PS5](https://github.com/sainsaji/EVO-PLAYER-PS5)。
- 本仓库只新增翻译层与包裹改动，不修改第三方子模块，不内置任何上游二进制。
