---
name: project-jenkinsscripts-mail-migration
description: JenkinsScripts repo 內各 job 的 mailNotify 從 emailext 遷移到 AAQ Sendmail Service 的進度追蹤
metadata: 
  node_type: memory
  type: project
  originSessionId: 88951887-3706-4688-9187-09709a53bf38
  modified: 2026-09-01T01:53:56.521Z
---

JenkinsScripts repo（`git@git.synology.inc:snq/JenkinsScripts.git`）內的 groovy job 正在把寄信機制從 Jenkins `emailext(...)` 換成透過 docker 容器呼叫 `python-synociutil` 的 `send_mail.py`（AAQ Sendmail Service）。改法固定模式：`mailNotify()` 內改成 `node("$NODE") { stage('pull mail util'){ dir("source/python-synociutil"){ git checkout python-synociutil master } } ; sendMail(subject, body, to) }`，另外新增 `sendMail()`（用 `docker run` + `withCredentials([string(credentialsId: 'mailservice-token', ...)])` 執行 `send_mail.py`）與 `@NonCPS def q(String s)` shell-quote helper。寄信內容（subject/body/收件人變數邏輯）本身不變。

**已完成並 push 到 master**：
- `srm/SynoCamReleaseSynocamlibJob.groovy`（最早驗證成功的範本，commit 早於本輪）
- `srm/SynoCamReleaseJob.groovy`
- `srm/SRM_nano_upgradeJob.groovy`
- `srm/SRM_build_testJob.groovy`
（三份於 2026-09-01 一起 commit `76ad010` push，diff 逐一核對過只動了 mailNotify 尾巴，132 insertions / 18 deletions）

**尚未驗證**：上述四份改完後都還沒有實際觸發一次 Jenkins build 去確認新的 sendMail 路徑真的能寄出信（`SynoCamReleaseSynocamlibJob` 當初有做過這步，這輪三份新改的沒有）。

**Why**：舊的 `emailext` 寄信機制要換成統一的 AAQ Sendmail Service（原因未在對話中明確說明，可能是舊 mail plugin 停用或統一寄信管道的公司政策）。

**How to apply**：若之後在 JenkinsScripts repo 遇到其他還在用 `emailext(...)` 的 job，可比照上述四份的改法模式直接遷移；改完後記得排一次實際 build 驗證寄信，而不是只核對 diff。
