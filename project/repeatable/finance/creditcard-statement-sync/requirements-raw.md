# 原始需求（verbatim）

> 逐字保留使用者原話，不改寫、不摘要。新需求 append 在最下面。

---

## 2026-09-01 · session `claudecode-68` · 建立本專案

**訊息 1**：
```
我的 SKILL 裡面有一個負責記帳的
會讀取 \\192.168.14.14\download\CreditCard
然後記錄到我的 google 試算表裡面
幫我把這個建立一個記帳專案
在 C:\ClaudeCode\workflow-backup\project\repeatable
然後我要記錄八月份的
```

**訊息 2**（同一輪中途插入）：
```
R:\CreditCard
```

**訊息 3**：
```
你理解錯誤
```

**訊息 4**（回答 AskUserQuestion 的澄清）：
```
那個路徑放帳單的
你先找到 SKILL 才會知道
在收集齊資料以前不要下定論
QA mode 都已經跟你這樣說了
```

**當下判定**（非使用者原話，記錄當次澄清結果供追溯）：使用者指出 Claude 在讀 `skills/creditcard-statement-sync/SKILL.md` 之前就先斷言「R:\CreditCard 是路徑，不用 UNC」，屬於未經查證先下結論。查證後 `SKILL.md`「依賴」章節確認實際依賴路徑為 `R:\CreditCard\`，與使用者第二則訊息一致，但流程錯誤（結論早於證據）已被使用者指出。
