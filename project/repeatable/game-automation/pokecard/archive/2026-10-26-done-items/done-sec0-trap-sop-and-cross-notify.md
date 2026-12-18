# sec=0陷阱固化進SOP，通知Nikke/GF2套用

**狀態**：已完成
**記錄日期**：2026-09-10（續）

## 內容

使用者明確要求「gf2和nikke也要套用這個做法」，不要讓同一種坑只在pokecard學到教訓。把`pic_click()`的`sec=0`陷阱明確寫進`skills/game-sikulix-template-recapture/SKILL.md`（commit`e02eedf`），含排查方法與PokeCard實戰案例。

粗略grep出Nikke.py 41處、GF2.py 19處`sec=0`——不做風險等級判斷，留給各自腳本的session用自己context判斷。用`SendMessage`通知Nikke、GF2兩個session，附完整背景與grep數字，明確表示不會自己動手改他們的腳本。

使用者裁決：「出問題沒關係，都是得學習跟累積經驗，怕的是自以為是原地踏步鬼打牆重複問題一直犯」——已落實為SOP固化+跨session通知，不是自己代勞改別人的腳本。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §12（重複出處）
