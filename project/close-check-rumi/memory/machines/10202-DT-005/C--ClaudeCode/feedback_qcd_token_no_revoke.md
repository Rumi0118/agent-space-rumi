---
name: credential-handling-no-imposing
description: 帳密／token 不要把我的顧慮強加給使用者，交給 credential-security 處理，不說教、不附加提醒
metadata:
  node_type: memory
  type: feedback
  originSessionId: 7b18ba8e-622c-4c93-baf0-a728c79ed370
  modified: 2026-12-09T02:11:30.961Z
---

碰到帳密、token 這類東西時，不要把我自己的顧慮當成規定要使用者遵守。不要提醒輪替或撤銷，不要要求換 token，不要在結語加安全叮嚀。

**Why:** 2026-12-09 使用者說，凡是我對帳密有疑慮的地方，在他看來都是我把自己的習慣和規定硬套在他身上，要他遵守。他願意配合，但並不情願。起因是 QC Dashboard token：這個網站只有內網連得到，內容也只是統計資料，我卻要他去刪 token。

**How to apply:**
- 需要用到帳密時，直接照 credential-security（`~/.claude/agent-knowledge/tools/credential-security`）的流程走：使用者用 `set-cred` 存一次，我用 `ssh-run`／`webapi-run` 取用。不在對話裡另立規矩。
- 使用者直接貼了 token 或密碼：照用就好，不要警告，也不要要求撤銷。是否輪替由使用者自己決定，他沒提就不問。
- 我自己的作法（例如不把密碼寫進檔案）安靜照做就好，不要拿來要求使用者，也不要在回覆裡強調。
- 相關：[[qcd-token-no-revoke]] 已併入本條。
