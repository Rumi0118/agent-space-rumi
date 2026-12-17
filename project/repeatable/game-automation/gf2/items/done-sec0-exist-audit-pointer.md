# `sec=0` exist-check 稽核（PokeCard 轉知的坑）

**狀態**：待辦（open，預防性稽核，無已知實際失敗證據）
**發現日期**：2026-09-10

## 內容

PokeCard 傳訊轉知使用者要求：`common.pic_click(sec=0)` 是零等待即時檢查（不是 timeout 太短），已寫進 `skills/game-sikulix-template-recapture/SKILL.md`，請 Nikke/GF2 也評估自己腳本裡的同類呼叫，避免重複踩坑。

完整逐項稽核表：`../runtime/sec0-exist-audit.md`（不屬於本次儲存樣式遷移範圍，維持原位）。

稽核結果：GF2.py 18 處活躍 `sec=0` 呼叫（1 處已註解），13 處包在重試迴圈裡風險低；5 處（`GetRewardClick()` 107-109 行、`BackTitle()` 「Normal Check」161-167 行）是連續零等待鏈，風險中高，但 `BackTitle()` 這幾處有外層迴圈兜底（跟 PokeCard 案例的關鍵差異——PokeCard 那邊沒有外層迴圈接住），目前沒有已觀察到的實際失敗證據，屬預防性風險。修法已備好（比照同函式旁既有等待值改成非零 `sec`），只等裁示。

**disposition**：open——屬「還沒出事、主動防範」，依 `agent/AGENT.md` 規則 6（commit/push 前先問使用者）不直接改。

## 待使用者決定

- 5 處中高風險呼叫要不要現在改成非零 `sec`？

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「不改，結案成預防性觀察」：5 處 sec=0 不改程式；結案，日後出現實際失敗再重新開案。

## 結案（2026-11-12，/game-fix --all 階段 C）
依 11-11 裁示結案為「預防性觀察」：不改程式碼；`BackTitle()`／`GetRewardClick()` 的 sec=0 鏈日後若出現實際失敗再重新開案。無 live 驗證事項。

已搬至 `agent/AGENT.md` 硬性規則 11／12（2026-11-22 領域規則掃描）。
