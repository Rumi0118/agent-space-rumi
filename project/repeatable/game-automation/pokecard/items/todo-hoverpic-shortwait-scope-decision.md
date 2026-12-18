# `WheelToTarget()`的`hoverPic`短等待（型態C）是否併入既有Contract追加範圍

**狀態**：待辦（待使用者裁示）
**記錄日期**：2026-09-15

## 內容

2026-09-15分析`PersonalEnterLimit()`的RED LIGHT型態時發現的型態C：`WheelToTarget()`內部507-508行`region.exists(hoverPic, 2)`——2秒短等待找不到錨點圖時中斷（`WheelToTarget hoverPic fail break`）。這跟既有`plans/pokecard-personalenterlimit-wheeltarget-timeout`Contract（commit`e13f390`）修的`clickCheck`零/短等待是同一個缺陷家族，只是不同參數——該Contract當時只加了`click_check_sec`，沒有動`hoverPic`這一行的`2`。

要不要把`hoverPic`納入那份既有Contract的追加範圍（走`contract-amend:`），或另開新Contract，留待使用者裁示。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「合併成一件來查 (Recommended)」→ 本項併入統一追蹤項 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md);本項保留作證據,`待裁示` 標為已裁示(統一在合併項處理),不再各自追加待裁示。

## 2026-12-05 `/game-fix --all pokecard`
- 本項是證據紀錄，狀態追蹤在 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md)（11-10 裁示合併）。
- 本輪合併項有動到的是 selfPVP 進場（`EnterBattleSelfNew`，12-05 接入）；本項記的症狀不在那次改動裡。
- 現況（Detail log，11-01 起）：`WheelToTarget hoverPic fail break` 最後一次 11-28（當日 18 筆）。
