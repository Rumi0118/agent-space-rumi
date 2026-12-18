# TODO — 是否建立通用的「連續N次畫面辨識全部落空」主動告警機制（2026-09-17提出的一般性構想，尚未裁示）

## 內容

這是從 [todo-selfpvp-win-holo-reveal-not-recognized.md](todo-selfpvp-win-holo-reveal-not-recognized.md) 那次事故（account2卡在「稀有卡獲得」畫面3小時49分，靠13/14分鐘等級的既有timeout完全解不開，因為問題是圖片辨識落空、不是等待不夠）拆分出來的**一般性構想**，跟那次事故的具體修復（幫那張特定畫面裁新樣板圖）是兩件事，不合併討論：

那次事故點出一個更通用的缺口：`BattleSurrender()`/`BattleResult()`（或其他函式）**連續N次呼叫、每一張候選圖都Not Found**這種模式，目前完全沒有專屬的偵測機制——只能等對應的`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`這類**通用**逾時常數最終觸發，中間可能靜默卡好幾小時都沒人知道（這次是使用者自己剛好去確認才發現）。

## 待裁示

要不要建立一個**通用**（不限self_pvp、不限PokeCard）的機制：偵測到「同一個檢查點連續N次呼叫全部Not Found」時，主動做一次高顯著度的告警（例如截圖+特殊log標記，或未來串通知），跟現有「等到某個XXX_TIMEOUT才放棄」的被動保底機制分開、互補——這個機制的目的是**提早發現「畫面辨識落空」這類precision類問題**，不是取代既有的timeout安全網。

本項純粹是構想記錄，尚未評估要不要做、怎麼做、影響範圍多大（可能涉及`common.py`共用函式，會牽動Nikke/GF2/GF三支腳本，需要跨session協調），不在本項自行展開設計。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 重新判定（2026-12-05，`/game-fix --all pokecard`）→ 併入既有做法後結案

- 11-10 裁示後的第 2 輪計畫（[phase-b](todo-phase-b-round2-active-plan-20261110.md)）把「連續 N 次落空通用警報」併入 `BackTitle` 通用退回階梯，不另做警報機制。
- 現役碼有 `BackTitleGenericStep`（`PokeCard.py:398-418`）；11-17 起的主 log 有 `BackTitle generic` 行（live 有走到）。
- 範圍限制：只涵蓋走到 `BackTitle` 的落空，不是每一個檢查點；本檔起因的稀有卡畫面另有自己的 item（[win-holo](todo-selfpvp-win-holo-reveal-not-recognized.md)）。
