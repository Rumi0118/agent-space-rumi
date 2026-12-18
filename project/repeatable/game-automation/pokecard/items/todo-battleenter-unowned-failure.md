# `BattleEnter`失敗（型態B）目前無任何Contract認領

**狀態**：待辦（待使用者裁示）
**記錄日期**：2026-09-15

## 內容

2026-09-15分析`PersonalEnterLimit()`的18次RED LIGHT時，精確分類出3種型態：型態A（10次，`WheelToTarget_level`的`clickCheck`零/短等待，屬既有`plans/pokecard-personalenterlimit-wheeltarget-timeout`Contract範圍）、型態C（1次，`hoverPic`短等待，同一缺陷家族但該Contract尚未修過這個參數，見另一則todo）、以及**型態B（7次，`WheelToTarget_level`其實成功、失敗在下一步`BattleEnter`）**。

型態B目前沒有任何Contract負責。要不要開新Contract處理，或先觀察更多真實案例再決定，留待使用者裁示。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「合併成一件來查 (Recommended)」→ 本項併入統一追蹤項 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md);本項保留作證據,`待裁示` 標為已裁示(統一在合併項處理),不再各自追加待裁示。

## 2026-11-20 補（/game-fix --all pokecard 單跑觀察，win_target=1）
### 事實
- `PokeCard_2026-11-20_Log.txt`：22:37:55 account1 精英列 `Found`（0.85）→ 22:37:56 `BattleEnter fail`；22:38:04 再次 `Found` → 22:38:05 `BattleEnter fail`。之後 22:49 起 account1 對戰，勝負如常（22:48:42 `Battle defeated`、22:49:07 `Battle win`）。
- 該 `BattleEnter fail` 兩次都緊接在精英列命中之後 1 秒內；沒有對應截圖。
### 不能說
- 不能說兩次 `BattleEnter fail` 與精英樣板、滾動或單跑設定（win_target=1）有關；只是同時序。
### 待裁示
- 無。沿用本 item 既有判斷；本筆是同症狀新樣本。

## 2026-12-05 `/game-fix --all pokecard`
- 本項是證據紀錄，狀態追蹤在 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md)（11-10 裁示合併）。
- 本輪合併項有動到的是 selfPVP 進場（`EnterBattleSelfNew`，12-05 接入）；本項記的症狀不在那次改動裡。
- 現況（Detail log，11-01 起）：`BattleEnter fail` 最後一次 11-28（當日 13 筆）。
