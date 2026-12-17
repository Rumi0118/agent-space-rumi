# game-scheduler：9/6 11:34 為何在 Nikke 還在跑時觸發 PokeCard

**狀態**：已結案（2026-11-30 使用者：不記得；程式碼證據指向 tray 手動點擊，與 Nikke 卡死無因果、之後未重現）
**發現日期**：2026-09-06

## 內容

game-scheduler session 查完回報，跟交接時的假設不一樣：
- 排除「pending queue 自動觸發」——現行 `game-scheduler.ps1`（v1.4.0，2026-08-30 部署）已經把 2026-08-25 那套排隊機制整個移除，`Invoke-Tick` 根本不會碰 PokeCard
- `[11:34:57] Triggered PokeCard` 這行 log 格式，程式碼裡只有兩個來源會寫：tray 選單點擊、或 `Invoke-Tick`（已排除）——推論是有人手動點了 tray，但這跟 PokeCard session 之前的說法對不上（那句話只排除了 AI session 自己觸發，沒有排除使用者本人手動點擊）
- common.py 的原子鎖修復（`os.O_CREAT|O_EXCL`）三方都查證一致存在，但沒人承認是自己主動去改的，來源不明

**已排除**：這次同時跑起來**不是**造成 Nikke 卡死（[[done-client-load-failure-incident-f14]]）的根因（根因是客戶端截入失敗＋計數器門檻太高），兩件事是平行、非因果關係。

**已交接**：2026-09-06 使用者指示交給另一個 session（`claudecode-ad`，session_id `local_70798725-6a0d-4797-a024-0437e8c75bec`，標題「Game scheduler project review」）查，結論會存在 `project/repeatable/game-automation/game-scheduler/`，不在本專案範圍內繼續追。

## 待使用者決定

**唯一使用者能回答的關鍵問題**：9/6 11:34 前後有沒有手動點過 tray「立即執行 PokeCard」？這決定了整件事是人為操作還是程式問題。
