# AGENTS.md

给其他 AI 助手的说明：本仓库是 TCL 电视（ak30a5, Android 9, 1080p）桌面+软件还原包，2026-12-18 只读导出。

- 默认桌面 com.tcl.cyberui/.MainActivity（7.5.00.6819）；第三方应用 7 个（TVBox 俊版/TVBox/MyEmby/Jellyfin/YouTube Fire TV/TV Remote IME/Orchard 屏保），清单与 SHA-256 在 data/apps.tsv。
- APK 在本地 apks/（8 个含桌面更新包，188MB），.gitignore 排除、不进 git；还原前确认 apks/ 已从备份拷入。
- 还原：电视开网络 ADB → adb connect <IP>:5555（电视上点允许）→ ./restore.sh <IP>（装 APK→设默认桌面→禁用13+隔离18）→ 按 README 验证三条命令 → 重启，Emby/Jellyfin 重新登录、TVBox 重新加源。
- 配套仓库 tcl-tv-debloat 有 31 包逐个功能标注。
- 不得把电视 IP、序列号、MAC、账号凭据写进本仓库。
