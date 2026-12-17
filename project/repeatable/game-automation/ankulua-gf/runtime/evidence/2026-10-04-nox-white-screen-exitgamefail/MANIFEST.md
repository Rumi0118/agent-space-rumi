# 證據封存 — 2026-10-04 Nox 畫面全白，GFTitle＋ExitGameFail 空轉（10-03 18:55 起，至少 15 小時）

**封存時間**：2026-10-04 ~10:05　**來源**：`D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\`（`cp -p`，內容未改）

| 檔案 | 已看？ | 內容（事實） |
|---|---|---|
| `0951_GFTitleGFExitGame_white.png` | 是 | `GFTitle` 第 25 輪重置前的快照：**整張全白，無任何 UI** |
| `0953_ExitGameFail_white.png` | 是 | `GFExitGame()` 連按 Home 3 次仍找不到 Nox 桌面後的快照：**整張全白** |
| `GirlsFrontline_Oct_03_main_final.txt` | — | 10-03 主 log 最終版 |
| `GirlsFrontline_Oct_04_main_snapshot-1000.txt` | — | 10-04 主 log 至 10:00 |
| `detail_Oct03_1850-1915_onset.txt` | — | Detail 節錄 18:50~19:15（正常 → 起點） |
| `Ankulua_2026-10-04_head40.txt` | — | SikuliX 端 `Ankulua` log 前 40 行（每 5 分鐘 start/done，無任何偵測／重啟紀錄） |
| `machine-snapshot_2026-10-04_0958.txt` | — | 機器快照（RAM、Nox VM 工作集、Claude desktop 行程數） |

**讀圖結論（僅限已看的 2 張）**：兩張都是全白——腳本「看不到任何畫面」，所以 `CombatIcon.png`、`Desktop.png` 都找不到。這與前三次（有畫面、有彈窗）**是不同的失敗型態**。
