---
name: feedback-gitlab-secret-scanner-url-pattern
description: git.synology.inc（GitLab）pre-receive hook 會擋含 scheme://[REDACTED]@host 樣板的文字，即使是文件裡的佔位符範例
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f6fe7700-0584-46e0-bc8e-5d617bf50e5b
  modified: 2026-09-01T08:53:16.403Z
---

寫進 claude-skills repo（或任何 git.synology.inc 上的 repo）的文件，不要用字面的
`https://[REDACTED]@host/...` 這種 URL 樣板，即使 user/token 只是佔位符（例如
`<token>`）也一樣會被擋。

**Why**：git.synology.inc 的 GL-HOOK（secret scanner）用 regex
`[a-zA-Z]{3,10}:\/\/[^$][^:@\/\n]{3,20}:[^$][^:@\n\/]{3,40}@.{1,100}` 比對
"Password in URL"，只看字串形狀、不管內容是不是真的密碼，佔位符一樣命中。2026-09-01 在
[01-intro/1. git-setup/README.md] 寫 `https://[REDACTED]@git.synology.inc/...`
說明 HTTPS+token 連線方式時被 push 擋下（`hook declined`）。改成純文字描述（scheme 是
什麼、帳號密碼欄位各放什麼）才 push 成功。

**How to apply**：之後要在文件裡示範「URL 裡帶帳密/token」的組成方式，一律用文字拆解
描述（例如：「scheme 用 https，帳號固定填 X，密碼欄位放 token」），不要寫出完整的
`scheme://[REDACTED]@host` 字面字串，即使打算之後替換成真值也不行——一旦進了要 push 的
diff 就會被擋。

若不小心已經 commit 了觸發此規則的內容且尚未 push，用 `git rebase -i` 對該 commit 做
`fixup`/內容修正即可修復，不需要 reset 整段歷史；rebase 時要小心避開其他 session 在
同一分支上夾入的不相干 commit（見 [[dont-force-push-others-dirty-tree]]）。
