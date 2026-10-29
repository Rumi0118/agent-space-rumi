---
name: feedback-synoagentcli-shell-special-chars
description: Python subprocess shell=True 呼叫 synoagentcli 時值內 < > & | ^ % 會被 cmd 解讀；用 JSON \uXXXX 轉義
metadata:
  type: feedback
---

呼叫 `synoagentcli office spreadsheet values update --values-json` 時，Windows `shell=True` 會讓 cmd 解讀值內的 `<>&|^%`（例：`<cam ip>` 被當重導向，rc=1「系統找不到指定的檔案」）。

**Why:** r18 寫 K/L 欄時踩到，除錯期間還誤寫過測試值到歷史頁。
**How to apply:** `json.dumps(vals, ensure_ascii=True)` 後把上述字元替換成 `<` 等；寫完用 export diff 驗證只有預期格變動；console 輸出為 cp950 要用 bytes 解碼。另：STATE.md 含他人 WIP 時不可 commit。
