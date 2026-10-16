# 專案目標

1. 操作 Synology／公司內部 git repo 時，不用處理 SSH 中介主機和 git 的細節，也能正確完成。
2. 不需要 LLM 判斷的本機操作，不必讓 agent 每次現場想邏輯、燒 token。
3. allow 提示不再一直跳出來。

## 原則

- 不規範 agent 行為：目標的達成不依賴 agent 遵守規範。
- allow rule 可以新增、整理、刪除。
