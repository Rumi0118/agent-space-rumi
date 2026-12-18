# TODO — folder mode 部署前應強制檢查 process 存活狀態（SOP缺口，2026-09-17發現）

## 現況

`plans/pokecard-capturepic-battle-not-found-overwrite/` 執行過程中（2026-09-17），直接編輯了 `PokeCard.py` 並 commit/push，**沒有先做 `agent/AGENT.md`「2. 動手前的必檢清單」P1「PokeCard 是否正在跑」這個檢查**。事後（執行後審核階段）才發現：commit 完成時（22:51:10）有一個活著的 `PokeCard.sikuli` process（PID 13468/14284）早在 21:00:31 就已啟動——folder mode 下這個 process 記憶體裡仍是修復前的舊碼，要等它被重啟才會載入這次修復。當下同時觀察到 account2 正卡在 `STATUS_BATTLE`（跟本次修復要解決的原始事故同一種症狀），`Ankulua`/`GF2`/`Nikke` 排隊等鎖已超過2小時——使用者知悉後裁示暫不重啟介入，維持現狀。

完整細節見 [items/done-capturepic-battle-not-found-overwrite.md](done-capturepic-battle-not-found-overwrite.md) 與該 Contract 檔案本身 O2/O3 Evidence 段落。

## 根因

AGENT.md 的 P1 檢查清單存在，但**沒有任何機制強制在動手改 `PokeCard.py` 前真的執行它**——純粹依賴執行者自己記得讀 AGENT.md 並照做，這次就是漏掉了。folder mode 的特性（改 `.py` 檔案立即對下次某些讀取生效，但對「已經在跑的process」不生效，需重啟才吃到新碼）讓這個疏漏特別容易造成「commit了但沒真的部署」的誤解——git層面看起來完全正常（diff乾淨、push成功、三方HEAD一致），只有額外去檢查process存活時間才會發現問題。

## 待裁示

1. 要不要把 P1 檢查做成執行前的強制步驟（例如寫進一個小 script，改 `PokeCard.py` 前必須先跑過這個檢查並印出結果，而不是只靠文件提醒）？
2. 是否要擴大到 Nikke/GF2/Bahamut 等其他 folder-mode 或類似部署方式的腳本，看它們的對應 AGENT.md／PROJECT.md 是否也有同款「改完檔案就等於部署完成」的誤解風險？
3. 這次的資訊落差（git commit完成 ≠ 運行中process已生效）是否值得在 `sikulix-maintain-method` 方法論裡新增一條「folder mode部署後置檢查」，跟現有的方法論3/4並列？


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 重新判定（2026-12-05，`/game-fix --all pokecard`）→ 結案（流程提醒，不做程式）

- 11-10 裁示後的第 2 輪計畫：「改程式前強制檢查行程」只寫成流程提醒，不做程式。
- 已寫入常駐文件：`STATE.md`「流程提醒」段、`agent/AGENT.md` 必檢清單 P1。內容：執行中的 java 不會載入改過的 `.py`；改完要比對行程啟動時間與檔案修改時間，舊行程那一輪跑的仍是舊碼。
- 排程已排了一輪預期卡住的舊版 java 時的處理，另見 skill `game-fix` 規則 8(a)。
