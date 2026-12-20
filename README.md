# EVO Player 简体中文版（PS5）

基于 [EVO-PLAYER-PS5](https://github.com/sainsaji/EVO-PLAYER-PS5) v0.14.5 的**完整简体中文汉化版**：
界面文案、词表与 MiSans 中文字体全部内嵌，一个 `.ffpfsc` 文件装上去就是中文界面，
不用额外传字体、不用装语言包、不用改主机上的任何配置。

> **下载 / 更新**：https://github.com/liweili/EVO-PLAYER-PS5/releases/tag/v0.14.5-zhCN
> （单文件镜像、同内容 `-pro` 别名、文件夹版 zip、pkg 安装包与 SHA256SUMS 都在这一页）

---

## 为什么要做这个版本

上游 EVO Player 是 PS5 越狱主机上体验最好的原生播放器之一，但界面只有英文。
早先的汉化只能对编译好的 `eboot.bin` 做**等长二进制替换**：中文 UTF-8 每字 3 字节，
短标签和长句塞不进英文原槽位，v0.13.7 上 1094 条词表实际只替换了 546 处 / 513 条，
约一半仍是英文；字体还得单独放进 `/data/evoplayer/fonts/`，漏放就是满屏 `?`。

这个版本从源码层解决问题：把界面文案包进翻译层重新编译，覆盖率不再受字节长度约束，
字体直接打进资源包。整套方案已在 PS5 真机上跑通，是目前最完整、也最省事的中文方案。

## 汉化内容

| 项 | 说明 |
| --- | --- |
| 界面词表 | **1236 条**，覆盖导航、文件浏览、播放 OSD、字幕、设置分组、媒体服务器、IPTV、对话框与提示，含 v0.14.5 新增文案 |
| 翻译层 | `projects/evoplayer/i18n-zh/`：`evo_tr()` 查表 + 内置表，未收录的文案自动回退英文，不空白、不崩溃 |
| 中文字体 | **MiSans Regular（常规 400）** 内嵌进 RML 资源包，简体中文标准字形、笔画饱满清晰，随镜像一起分发 |
| 词表校验 | 占位符与格式串（`%s`、`%d%%` 等）逐条比对，英文 key 与译文一一对应 |
| 运行时覆盖 | 把 `英文<TAB>中文` 的 `zh-CN.tsv` 放到 `/data/evoplayer/lang/zh-CN.tsv`，重启即可改任意译文，无需重刷镜像 |

## 兼容性

- **与上游完全同源**：基于 v0.14.5 源码，保留全部播放功能、硬件解码、外观与操作逻辑，不是魔改分支。
- **一个包通吃两种主机**：跟随上游 v0.14.5 的内存模式调整，同一份镜像在普通 PS5 与 PS5 Pro 上都能用，Pro 自动获得约 1.2 GiB 额外显存；`-pro` 文件只是同一镜像的旧名别名，方便老版本在线更新。
- **安装方式任选**：ShadowMountPlus 识别 `.ffpfsc`，文件夹版 `.zip` 走常规 homebrew 启动器，`.pkg` 交给主机安装包管理器；从 **Games** 行启动，与原有工具链、目录布局兼容。
- **格式支持不变**：4K HDR10 / HLG / Dolby Vision、HEVC / H.264 / VP9 / AV1、TrueHD / DTS-HD MA 等硬件解码与音频透传能力原样保留。
- **向后兼容**：上游日后新增而词表未收录的文案显示英文，不影响功能；可用运行时词表随时补齐。
- **新特性一并保留**：PS5 媒体遥控器、手机 Lite 遥控布局、YouTube 投屏修复、录制内容浏览、AI RESTORE 动画修复、按文件记忆字幕选择等 v0.14.5 更新全部可用。

## 优化效果

- **覆盖率**：源码级包裹，不受等长替换的字节数限制；旧方案受长度约束放不下的短词与长句，现在全部可以翻译。
- **安装步骤**：从「文件夹 + 替换 eboot + 单独传字体」压缩为**传一个文件**。
- **中文渲染**：MiSans Regular 常规字重内嵌，中文走 FreeType + HarfBuzz 合成与 SDF 图集，字形规整、粗细均匀，不再依赖主机目录探测；遇到缺字形也不会变成 `?` 满屏。
- **译法一致性**：统一术语表约定，占位符、格式符、大小写形态逐条校验，避免机器批量替换常见的串位与误替换。
- **构建质量**：CI 用固定工具链（clang 18 / PS5 Payload SDK v0.42 / FFmpeg 7.1.1）可复现构建，签名与镜像完整性校验通过，附 `SHA256SUMS.txt`。

## 安装（三步）

1. 从 [Release 页面](https://github.com/liweili/EVO-PLAYER-PS5/releases/tag/v0.14.5-zhCN) 下载 `EVOPlayer-*-PPSA99039.ffpfsc`（PS5 与 PS5 Pro 通用）。
2. 退出正在运行的 EVO（PS 键关闭，或 **设置 → 系统与诊断 → 退出 EVO**；文件被占用会覆盖失败）。
3. 用 FTP 把文件放到主机 `/data/homebrew/`，ShadowMountPlus 检测到变化会自动挂载；否则从 **Games** 行手动启动。

想用安装包方式，取同页的 `.pkg` 交给主机安装器即可；更细的说明与校验和见 [Release 正文](https://github.com/liweili/EVO-PLAYER-PS5/releases/tag/v0.14.5-zhCN)。
当前内存模式可在 **设置 → 系统与诊断 → 内存** 里确认。

## 自定义译文

内置词表已覆盖 1236 条；想改某句译文，不必重编译、也不必重刷镜像：

```
英文<TAB>中文
```

按此格式写 `zh-CN.tsv`，放到 `/data/evoplayer/lang/zh-CN.tsv`，重启 EVO 生效。
运行时词表优先于内置词表，改坏了删掉文件即可回到默认中文。

## 自己构建

```bash
git clone -b zhCN-v0.14.5 https://github.com/liweili/EVO-PLAYER-PS5.git
cd EVO-PLAYER-PS5
docker compose build
docker compose run --rm ps5-dev bash -lc \
  './scripts/build-ffmpeg.sh --profile minimal --install && ./scripts/package-app.sh --ffpfsc'
```

构建会拉起固定工具链容器；大体积工具链包可预置到 `offline-cache/` 走本地缓存（见该目录 `README.txt`）。
CI 发布时用的是 `--ffpfsc --zip --pkg`，会一次产出三种形态。

## 项目结构与历史

- `projects/evoplayer/i18n-zh/` — 现行翻译层、词表与 Makefile 集成
- `projects/evoplayer/assets/fonts/MiSans-Regular.ttf` — 内嵌中文字体，许可说明见同目录 `MiSans-LICENSE.txt`
- `zh-cn-legacy/` — 早期 v0.13.x 文件夹版 / `eboot.bin` 等长替换方案的完整归档，演进说明见 [MIGRATION.md](zh-cn-legacy/MIGRATION.md)
- `.github/workflows/release.yml` — tag 触发的 CI 构建与发布

## 关于上游与许可

本项目是 [sainsaji/EVO-PLAYER-PS5](https://github.com/sainsaji/EVO-PLAYER-PS5) 的汉化 fork，
遵循 **GPL-3.0-or-later**。播放器本身、硬件解码与界面框架的全部功劳属于原作者及
ps5-payload-dev、ProsperoPlayer、ps5-homebrew-ui 等上游贡献者；这里只增加简体中文翻译层、
中文字体资源与相应的构建/发布配置。中文字体 MiSans 版权归小米所有，按《MiSans 字体知识产权许可协议》免费商用，本项目已在字体目录中注明。

有问题或想补译文，欢迎提 Issue（本仓库已开启 Issues）。
