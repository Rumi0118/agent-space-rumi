# CODE INDEX 尚有未逐行校對的部分

**狀態**：已結案（2026-12-08）
**發現日期**：2026-10-01

## 內容

`agent/PROJECT.md` 是以 grep 函式定義＋局部通讀建立，下列部分**只依函式命名推斷**，未讀內文：

| 檔 | 行數 | 狀況 |
|---|---|---|
| `GirlsFrontlineMission.lua` | 961 | 只讀函式清單；各關卡座標表（`GFMissionPosiRun`）、白圖活動（`GFSpeMissionWhite*`）內文未讀 |
| `GirlsFrontlineInitial.lua` | 541 | 未讀；所有 flag 的預設值與設定檔鍵名（`DataFile Set_r/Set_w`）都在這裡 |
| `GirlsFrontlineMissionFunction.lua` | 482 | 只讀清單；`GFMissionRemainCheck` 回傳碼只確認 88 與 1/4 |
| `GirlsFrontlineFactory.lua` | 535 | 只讀清單；資源權重分配（`GFGunMadeUsageWeighted`）未讀 |
| `GirlsFrontlineChangeTeam.lua`／`InfoRoom`／`LivingRoom`／`Moni`／`Resource` | 108~307 | 只讀清單 |
| `Maintain.lua` | 約 110 | 用途未確認（有自己的 `MainInterface`/`ProjectSetting`/`test1`） |
| `GirlsFrontline\image\` | 1192 項 | 未掃；哪些樣板圖被引用、哪些孤兒未查 |

另：限時活動（`GFSpeMissionWhite`、`GFMissionLimit`、`GFGetRewardLimitQuest`）是否有類似 GF2 `SpecialEndDate` 的到期日硬編碼，**未查**（若有，需照 `game-sikulix-limited-event-recapture` 類 SOP 處理，但該 SOP 針對 SikuliX）。

**disposition**：open（依需要逐檔補，改碼前先補要動的那一檔即可）。

## 待使用者決定

- 要一次補完，還是按需（動到哪檔補哪檔）？建議按需。


## 結案（2026-12-08，/game-fix --all gf）
- 按需補：改哪個檔先補那個檔的 CODE INDEX（項目原建議）。
