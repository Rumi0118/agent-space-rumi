# pokecard-selfpvp-s2-fix（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-selfpvp-s2-fix`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# PokeCard selfpvp s2 修復 — 主計畫

> 建立：2026-08-01 | 最後更新：2026-08-19 | 狀態：✅ 完成（核心目標達成）

## 問題摘要

`RunSelfPVP(5)` 子狀態機（selfpvp_s1→s2→s3→s4）無法完成導航。

**根因**：`handle_selfpvp_s2` 使用的 `1780299266720.png` 在現行遊戲 UI 已不存在；s2 handler 45 秒 timeout，等不到圖片後呼叫 BackTitle() fallback 回首頁。

**附帶問題**：
- 遊戲導航反應極慢（10-60 秒），每日 14:00 reset 後更慢（55+ 秒仍在 loading）
- 14:00 daily reset 觸發「日期已變更，將回到標題畫面」dialog，阻塞操作
- P/Invoke mouse_event 無法穿透 CRD dialog（根因未明）

---

## 技術背景

### 代碼位置

- 檔案：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`
- `handle_selfpvp_s1`：line ~772
- `handle_selfpvp_s2`：line ~785
- 最後 git commit：`f90ac3e`

### 圖片狀態

| 圖片 | 用途 | 狀態 |
|---|---|---|
| `1780299233569.png` | s1「與他人對戦」按鈕 | ✅ 有效 |
| `1780299266720.png` | s2 舊按鈕 | ❌ 已失效，需替換 |
| `1780299294630.png` | s3（待確認） | ❓ 未驗證 |
| `1780299480862.png` | s4（待確認） | ❓ 未驗證 |

### 座標（local screen，CRD 視窗）

| 帳號 | 「與他人對戦」按鈕 | 日期 dialog OK |
|---|---|---|
| account1 | (372, 732) | (425, 519) |
| account2 | (986, 732) | (1044, 519) |

- account1 region：x=301, y=26, w=516, h=965
- account2 region：x=1115, y=26, w=516, h=965

### 時間特性

- loading screen 出現：點擊後 17-43 秒
- loading 完成（子選單）：loading screen 後再等 20-30 秒
- daily reset 後：明顯更慢（55+ 秒仍在 loading）
- 建議 s2 timeout：**120 秒**

---

## 依賴關係

```
Phase 1（環境穩定）
  └→ Phase 2（s2 診斷）
       └→ Phase 3（圖片裁切）
            └→ Phase 4（代碼修正）
                 └→ Phase 5（部署驗證）
                           └→ Phase 6（知識沉澱，可獨立排程）
```

---

## Phase 1：環境穩定

**目標**：清除阻塞因素，讓兩帳號回到可操作狀態

- [x] 1-A：確認是否停 PID 11248（stale SikuliX IDE，無 `-r` 參數）
- ~~1-B：清除「日期已變更，將回到標題畫面」dialog~~ → **Won't fix**（只在 14:00 reset 時間點發生，價值不高）
- [x] 1-C：確認兩帳號穩定在「対戦」或「首頁」畫面（5/5 測試通過即確認）

---

## Phase 2：s2 畫面診斷

**目標**：截取「與他人對戦」載入完成後的子選單，識別新 s2 按鈕

- [x] 2-A：點「與他人對戦」，等 loading 完成後截圖
- [x] 2-B：識別子選單按鈕佈局（s2 目標）→ 確認 `pvp_private_pvp_btn.png` 有效
- ~~2-C：截取「日期已變更」dialog~~ → **Won't fix**（隨 1-B 取消）

---

## Phase 3：圖片裁切

**目標**：準備所有更新的樣板圖片

- [x] 3-A：s2 圖片確認有效 → 原圖 `1780299266720.png` 未失效，timeout 太短才是根因；已重命名為 `pvp_private_pvp_btn.png`（commit `6fbf250`）
- ~~3-B：裁切「日期已變更」OK 按鈕圖片~~ → **Won't fix**
- [x] 3-C：findAll 驗證 → 5/5 勝測試通過即確認
- [x] 3-D：s3 圖片有效（→ `pvp_use_password_btn.png`）
- [x] 3-E：s4 圖片有效（→ `pvp_private_room_header.png`）

---

## Phase 4：代碼修正

**目標**：修正 PokeCard.py 讓 selfpvp 流程實際完成

- [x] 4-A：架構改回 blocking `PersonalEnterSelfPVP`，timeout 30→90s（commit `9a8ed10`）；`handle_selfpvp_s1~s4` 已整個移除（commit `1e8f64f`）
- [x] 4-B：s1~s4 handler 全部移除，無殘留診斷碼
- ~~4-C：`BackTitle()` 加日期 dialog 防呆~~ → **Won't fix**
- [x] 4-D：更新 CHANGELOG.md（補 2026-08-11/12 三個 commit）

---

## Phase 5：部署驗證

**目標**：確認完整 selfpvp 流程成功

- [x] 5-A：git commit 完成（`6fbf250` + `061f719`）；已改 folder mode，不再打 .skl
- [x] 5-B：**驗收通過** — 「修改後 38 分鐘完成 5/5 勝」（commit `9a8ed10` 記錄）

---

## Phase 6：知識沉澱

**目標**：把重要知識記錄，避免後續重踩

- [x] 6-A：更新 `game-sikulix-template-recapture` SKILL（補「timeout 誤判為圖片失效」排除步驟 + PokeCard 實戰案例）
- [x] 6-B：KNOWLEDGE.md 已記錄 `selfpvp-flow-step-timeout-too-short`（根因、實測數據、診斷路徑）
