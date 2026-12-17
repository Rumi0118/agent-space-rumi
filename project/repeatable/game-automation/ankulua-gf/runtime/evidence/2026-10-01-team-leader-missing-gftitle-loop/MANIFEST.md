# 證據封存 — 2026-10-01 第2梯隊缺隊長 → GFTitle 無限循環（13:15~20:12）

**封存時間**：2026-10-01 ~20:30（session ankulua-gf 建立日）
**事件**：10-01 12:33 換隊失敗 → 13:15 起遊戲彈窗「第2梯隊沒有分配隊長，請先配置。」→ `GFTitle()` 無限循環 416 分 39 秒 → 20:12:19 使用者在 Nox 補隊長後脫困。同型事件：09-30 04:02 起 34 小時（team 11 缺 leader，使用者回報）。
**對應 item**：`items/todo-team2-leader-dialog-stuck-since-1315.md`、`todo-gunchangeteam2leader-not-found-1233.md`、`todo-gftitle-no-escape-for-unknown-dialog.md`、`todo-round-2051min-stuck-0930-1001.md`、`todo-claude-desktop-load-sensitivity.md`
**來源**：`D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\`（含 `Detail\`）。`cp -p` 複製（保留 mtime）；截圖僅改檔名加時間前綴，**內容未動**。

## screenshots/

| 檔案 | 時間 | 原檔名 | 已看？ | 畫面（事實） |
|---|---|---|---|---|
| `1233_GFChangeInSpeGun_GunChangeTeam2Leader.png_fail.png` | 12:33 | `Detail\...GFChangeInSpeGun_GunChangeTeam2Leader.png_fail.png` | 是 | 「人形」選角清單，**畫面已完整渲染**（無載入中／轉場）；畫面內可見的卡片沒有目標槍；底部已選 4 人＋第 5 格空（「+」）。目標 `GunChangeTeam2Leader.png` 當下不在可視範圍內 |
| `1234_GFChange3Fail.png` | 12:34 | `GFChange3Fail_1234.png` | 是 | 「梯隊編成」，**梯隊 1** 被選中：4 人（維爾德Mk II／索米／MP41／二階堂咲）＋**第 5 格空（選擇角色）**。看不出梯隊 2 的隊長狀態 |
| `1248_ChangeQuickBackError.png` | 12:48 | `Detail\...ChangeQuickBackError.png` | **否** | 未開啟檢視 |
| `1312_GFMissionLongClickFail.png` | 13:12 | `Detail\...GFMissionLongClickFail.png` | **否** | 未開啟檢視 |
| `1313_GFMissionTeamInTimeout.png` | 13:13 | `Detail\...GFMissionTeamInTimeout.png` | **否** | 未開啟檢視 |
| `1315_GFMissionTeamInStartTimeout.png` | 13:15 | `Detail\...GFMissionTeamInStartTimeout.png` | **否** | 未開啟檢視 |
| `1315_GFMissionTeamInStartfail.png` | 13:15 | `GFMissionTeamInStartfail_1315.png` | 是 | 「梯隊編成」頁被彈窗蓋住：「**第2梯隊沒有分配隊長，請先配置。**」［前往編成］［自動編成］ |
| `1940_GFTitleGFExitGame_dialog.png` | 19:40 | `GFTitleGFExitGame.png`（19:40:32 版本，之後每次重置被覆蓋） | 是 | 主畫面（TeamA、工廠、編成）被**同一個彈窗**蓋住——重登後彈窗仍在，證明是存檔狀態而非暫時卡頓 |

> 09-30 04:02 的 `GFMissionTeamInStartfail_0401.png`（34 小時事件起點）**在 0AutoLog 找不到**，未封存；可能在 NAS 封存（未查）。

## logs/

| 檔案 | 內容 |
|---|---|
| `GirlsFrontline_Oct_01_main_snapshot-2012.txt` | 10-01 主 log 全檔（截至 20:12 脫困；新→舊） |
| `GirlsFrontline_Sep_30_main.txt` | 09-30 主 log 全檔 |
| `detail_Oct01_1220-1319_team-change-to-stuck.txt` | Detail 節錄 12:20~13:19：任務 52 結束 → 換隊 → `ChangeInSpe not find` → `MissionTeamIn` 逾時 |
| `detail_Oct01_1950-2012_loop-and-recovery.txt` | Detail 節錄 19:50~20:12：GFTitle 循環最後階段 → 重登 → 20:12:19 `BackToTitle` 脫困 |
| `detail_Sep30_0300-0409_team11-onset.txt` | Detail 節錄 09-30 03:00~04:09：34 小時事件起點（`LongClickFail` 連發 → `TeamInStartfail_0401`） |
| `machine-load-snapshot_2026-10-01_1950.txt` | 機器負載快照（CPU／RAM／Nox／Claude desktop） |

## 讀圖結論（僅限已看的圖，非猜測）

1. 12:33 的失敗畫面是**完整渲染**的選角清單，不像載入中；目標槍卡不在可視範圍。→ 這一次比對失敗**看起來不是渲染延遲**，更像是「目標不在畫面內」（例如需要捲動／已被其他隊伍占用）。**這只是單張截圖的判讀**，不足以排除負載造成其他時間點的失敗。
2. 12:34 看到**梯隊 1 少 1 人（第 5 格空）**；彈窗說的是**梯隊 2 沒隊長**——兩者是否同一個換隊流程的後果，**尚未證實**。
3. 13:15 與 19:40 彈窗相同；使用者於 20:12 前補隊長後 GFTitle 跳出（log 驗證）。
