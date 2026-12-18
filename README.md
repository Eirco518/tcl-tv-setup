# TCL TV Setup — TCL 电视桌面与软件还原包

> Recorded from a real TCL TV (`ak30a5`, Android 9, build `PPR1.180610.011.20220920`, 1920×1080) on 2026-12-18 via ADB (read-only export).
> 记录自一台真实 TCL 电视（`ak30a5`，Android 9，构建 `PPR1.180610.011.20220920`，1920×1080），2026-12-18 通过 ADB 只读导出，未改动电视状态。

Goal: on a new/replacement TV, an AI assistant can restore the same desktop + apps + debloat state in one run.
目标：换新电视时，让 AI 一键还原同样的桌面、软件和精简状态。

Companion repo: `tcl-tv-debloat` (the 31-package disable/remove list with per-package functions).
配套仓库：`tcl-tv-debloat`（31 个禁用/隔离程序清单及逐个功能标注）。

## Desktop 桌面

- Default launcher / 默认桌面：**`com.tcl.cyberui/.MainActivity`** (TCL CyberUI, stock launcher)
- Installed version / 已装版本：`7.5.00.6819.ce498c7` (update in `/data/app`; stock `7.2.60.4559.d301f16` in `/system/priv-app/TCL_ALL_CyberUI`)
- Verified via `cmd package resolve-activity -a android.intent.action.MAIN -c android.intent.category.HOME` → `isDefault=true`.
  已用上述命令验证为默认桌面。

## Apps 软件清单 (7 third-party + launcher)

| Package 包名 | Name 名称 | Version 版本 | APK |
|---|---|---|---|
| `com.tcl.cyberui` | TCL CyberUI 桌面 | 7.5.00.6819.ce498c7 | `apks/com.tcl.cyberui.apk` (57M) |
| `com.github.tvbox.osc.jun` | TVBox 俊版 | 20260730-2340 | `apks/com.github.tvbox.osc.jun.apk` (50M) |
| `com.github.tvbox.osc` | TVBox | 20221202-1734 | `apks/com.github.tvbox.osc.apk` (14M) |
| `com.dh.myembyapp` | MyEmby | 0.3.1-alpha1 | `apks/com.dh.myembyapp.apk` (21M) |
| `org.jellyfin.androidtv` | Jellyfin Android TV | 0.19.9 | `apks/org.jellyfin.androidtv.apk` (21M) |
| `com.amazon.firetv.youtube` | YouTube (Fire TV) | 1.5.178.0 | `apks/com.amazon.firetv.youtube.apk` (13M) |
| `com.android.tvremoteime` | TV Remote IME 输入法 | 1.4.1 | `apks/com.android.tvremoteime.apk` (12M) |
| `app.orchard.tv` | Orchard TV 屏保 | 1.84-guard | `apks/app.orchard.tv.apk` (3.1M) |

Full manifest with SHA-256: `data/apps.tsv`. 完整清单含 SHA-256：`data/apps.tsv`。

⚠️ APKs are **not in git** (`.gitignore`: `apks/`, `*.apk`) — they were pulled from the TV (`pm path` + `adb pull`) and live only in the local `apks/` folder. Before restoring on a new TV, copy `apks/` from the backup, or re-download each app and verify against the SHA-256 in `data/apps.tsv`.
⚠️ APK **不进 git**，是从电视上拉下来的，只存在本地 `apks/`。还原前先把 `apks/` 从备份拷过来，或重新下载后用 `data/apps.tsv` 里的 SHA-256 核对。

## Debloat 精简状态

13 disabled + 18 removed for user 0 (incl. boot-ad service `com.tcl.bootadservice`). Raw export: `data/debloat-raw.txt`; per-package functions: companion repo `tcl-tv-debloat`.
禁用 13 个 + 隔离卸载 18 个（含开机广告服务）。原始导出 `data/debloat-raw.txt`；逐个功能见配套仓库。

## AI restore steps AI 还原步骤

```bash
# 1. On the new TV: enable developer options + network ADB debugging; note its IP.
#    新电视：开启开发者选项 + 网络 ADB 调试，记下 IP。
adb connect <TV_IP>:5555        # approve the prompt on TV / 电视上点允许

# 2. Make sure ./apks contains the 8 APKs above (copy from backup).
#    确认 ./apks 里有上面 8 个 APK（从备份拷入）。

# 3. One-shot restore: install APKs -> set CyberUI as default launcher -> apply debloat.
#    一键还原：装 APK → 设 CyberUI 默认桌面 → 应用精简清单。
./restore.sh <TV_IP>

# 4. Verify / 验证
adb -s <TV_IP>:5555 shell cmd package resolve-activity --brief \
  -a android.intent.action.MAIN -c android.intent.category.HOME   # expect com.tcl.cyberui
adb -s <TV_IP>:5555 shell pm list packages -3                    # expect the 7 apps
adb -s <TV_IP>:5555 shell pm list packages -d                    # expect 13 disabled
```

## After restore 还原后手动项

- Reboot the TV. 重启电视。
- Emby/Jellyfin: re-enter server address and log in (credentials are not in this repo). 重新填服务器并登录（凭据不在仓库里）。
- TVBox (both): re-add your source/interface config. 重新添加数据源配置。
- YouTube: sign in again if needed. 按需重新登录。
- If `set-home-activity` fails on the new firmware, pick CyberUI in TV settings → default launcher manually. 若设默认桌面失败，在电视设置里手动选 CyberUI。
- Other TCL models/firmware may lack some packages; `restore.sh` skips failures and continues. 其他型号缺包时脚本会跳过继续。

## License

MIT (scripts/docs only; APKs belong to their respective owners and are not distributed here).
