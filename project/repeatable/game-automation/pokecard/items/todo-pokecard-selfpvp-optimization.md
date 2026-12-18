# pokecard-selfpvp-optimization（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-selfpvp-optimization`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# PokeCard RunSelfPVP 收感謝流程優化

## 背景

`RunSelfPVP(5)` 是 PokeCard.py 的核心日常流程：
- 讓兩個帳號（account1 / account2）互相對戰，打到 win_target（5）場
- 目的是觸發每日「感謝」收集（`friend_click` 流程）
- 完成戰鬥後接 daily_get → daily_reward → mail_receive → exit

**原本問題**：兩帳號在 `Game_run` 主迴圈中串行處理，navigation 階段一個帳號跑完所有步驟才換另一個，互相等待約 110s。

---

## 已完成改動

### commit c6e6cc9（2026-07-30）— 初版，有 retry-click bug

### commit dcda82e（2026-07-31）— ✅ 正式版

### ① navigation 並行化

把 `PersonalEnterSelfPVP`（原 blocking `run_flow`，每帳號 ~55s）改成 sub-state machine：

| 狀態 | 偵測畫面 | timeout | 行為 |
|------|---------|---------|------|
| `STATUS_ENTER` → click 對戰按鈕 → `selfpvp_s1` | — | — | — |
| `selfpvp_s1` | `1780299233569.png`（PVP 頁） | 30s | 被動等待，出現才推進 |
| `selfpvp_s2` | `1780299266720.png`（私人對戰） | 45s | 被動等待 |
| `selfpvp_s3` | `1780299294630.png`（建立房間） | 30s | 被動等待 |
| `selfpvp_s4` | `1780299480862.png`（密碼畫面） | 45s | 被動等待 → `Self_pvp_password()` |

各 handler 用 `region.exists(..., 0)` 非阻塞，`Game_run` 主迴圈自然交替推進兩帳號。  
**無 retry-click**：未到達目標畫面時直接 return，不重複點擊前一按鈕。

**預期節省**：navigation 並行後省約 **50s / 局**。

**BackTitle 廣告處理**（與 selfpvp 無關）：  
`1785171938030.png` = MUMU 啟動廣告遮擋圖；`1785172034659.png` = 廣告關閉按鈕。  
BackTitle 以無條件 wait + conditional click 處理（intentional design）。

### ② BattleSurrender 去阻塞

`wait(14)` → `region.exists("1778060669371.png", 20)`：等偵測到敗北畫面才繼續，省最多 **10s / 局**。

---

## 剩餘固定等待（不可並行）

- `Self_pvp_password()`：account1 建房 ~15s + account2 加入 ~15s，兩帳號必須先後輸密碼，無法並行
- `BattleResult` 第一局：`wait=25s` 等戰鬥開始動畫消失（`1778060103485.png`）

---

## 驗證方法

在 SikuliX IDE 直接跑 `PokeCard.sikuli`（不走 SKL），觀察 log：

1. 確認 `selfpvp s1->s2` 在兩帳號之間交錯出現（代表並行有效）
2. `BattleSurrender` 後 `Battle defeated` 出現時間是否縮短
3. 全程順跑到 `friend_click` → `daily_get` → exit

---

## 待處理

- [ ] game-sikulix-index SKILL 裡 PokeCard 那行有「LimitEndDate 守衛」的錯誤描述（從來沒實作），需依 asset-set 規範修正
