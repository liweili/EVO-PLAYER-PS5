离线缓存目录 —— 加速本地 Docker 镜像构建
============================================================

背景
----
容器里 wget 走本机 TLS 中间人代理，速度只有 100~160 kB/s，
其中 pacbrew sysroot 有 325 MB，会卡很久。把下面 6 个文件用你自己的
下载工具（浏览器 / IDM / aria2 等，直连 CDN 速度更快）下载好，
按【目标文件名】放进本目录，再执行 docker compose build。
构建脚本会优先读这里的文件，秒过下载步骤。

⚠ 必须【完全重命名】为下表的目标文件名（大小写、版本号都要一致），
  因为脚本是按 URL 的文件名来查找缓存的。

文件清单（共约 386 MB）
------------------------------------------------------------
1) 目标文件名: cmake-3.31.6-linux-x86_64.tar.gz      (52.5 MB)
   下载链接: https://github.com/Kitware/CMake/releases/download/v3.31.6/cmake-3.31.6-linux-x86_64.tar.gz
   SHA256:   5a1133ff103c71eb5120e2cc3de922733e7d8a26a98ae716397e8676adb367bf

2) 目标文件名: ninja-linux.zip                        (0.12 MB)
   下载链接: https://github.com/ninja-build/ninja/releases/download/v1.12.1/ninja-linux.zip
   SHA256:   6f98805688d19672bd699fbbfa2c2cf0fc054ac3df1f0e6a47664d963d530255

3) 目标文件名: zlib-1.3.2.tar.gz                      (1.7 MB)
   下载链接: https://zlib.net/fossils/zlib-1.3.2.tar.gz
   SHA256:   bb329a0a2cd0274d05519d61c667c062e06990d72e125ee2dfa8de64f0119d16

4) 目标文件名: ps5-payload-sdk.zip                    (8.4 MB)
   下载链接: https://github.com/ps5-payload-dev/sdk/releases/download/v0.42/ps5-payload-sdk.zip

5) 目标文件名: ps5-payload-dev.tar.gz                 (325.7 MB)  ← 最大头，优先下
   下载链接: https://github.com/ps5-payload-dev/pacbrew-repo/releases/download/v0.39/ps5-payload-dev.tar.gz

6) 目标文件名: dav1d-1.5.1.tar.gz                     (1.5 MB)
   下载链接: https://github.com/videolan/dav1d/archive/refs/tags/1.5.1.tar.gz
   说明: GitHub 归档默认叫 1.5.1.tar.gz，请重命名为 dav1d-1.5.1.tar.gz
         （两种名字都能被识别）

提示
----
- GitHub 三个链接如果你的网络慢，可挂代理或用 ghproxy 之类的加速前缀，
  例如把 github.com 换成 https://ghfast.top/https://github.com
- 下完核对一下文件大小（见上），构建时会自动 SHA256 校验 CMake/Ninja/zlib。
- 本目录内容不会提交到 git（.gitignore 已排除）。
- 如果某个文件没放，构建会自动回退到原 wget 下载，不会失败。
