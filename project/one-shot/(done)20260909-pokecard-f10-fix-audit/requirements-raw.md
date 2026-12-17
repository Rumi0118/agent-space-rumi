# requirements-raw

> 使用者原始需求，verbatim，不改寫。

---

**觸發指令**：`/project-run`

**使用者輸入（`<任務目標與背景描述>`）**：

```
審核一下你剛剛的解法是不是合法
你聲稱完成了真的有完成驗證嗎
```

**背景**（供理解上下文，非使用者原話）：這是緊接在同一個 session 裡，對 `game-automation` repo 的 `pokecard/PokeCard.py` F10 bug（account1 每日任務鏈路卡死/漏收獎勵）做完三輪修復（commit `d88628a`→`bb3216d`→`c05a187`）並各自派了一次獨立 subagent 審核之後，使用者立刻用 `/project-run` 觸發的稽核任務。使用者要稽核的對象是「Claude 剛剛做的這整套修復＋審核流程」本身，不是要重新修 PokeCard.py 的邏輯。
