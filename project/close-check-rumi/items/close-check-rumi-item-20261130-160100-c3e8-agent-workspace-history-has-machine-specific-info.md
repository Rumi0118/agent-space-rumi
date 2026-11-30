# agent-workspace 的 git 歷史仍含個人機器資訊（synoci-environment-build 早期 commit）

## 現象

專案 `test-environment-maintain/synoci-environment-build` 的現行檔案已改成通用敘述（commit `dd3298496`、`ca1d834b6`），但較早的 commit `df13fb5d4`（建立專案）與 `16bbafa74`（記錄 NAS 725+ 拓樸）仍在 agent-workspace 歷史中，內含使用者後來要求不放共用區域的個人內容（機器型號、`/home/jenkins/agent-workspace` 路徑）。這兩個 commit 已推到上游 `git.synology.inc`。

```reverify
check: nas git -C /home/jenkins/agent-workspace log -1 --format=%h df13fb5d4
still-true-if: nonempty
check: nas git -C /home/jenkins/agent-workspace log -1 --format=%h 16bbafa74
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

清掉歷史要 rebase／filter-branch 後 force push 共用 repo 的 master，會改寫其他 session 與他人 clone 的基底，屬破壞性且影響他人的操作；且 agent-workspace 無本機 clone。是否值得改寫歷史（內容只是型號與內部路徑，非密碼或 token）屬使用者取捨。

## 建議下一步

預設不改寫歷史：現行檔案已通用，memory 已存個人資訊，風險低。若使用者認為必須清除，先協調所有使用 agent-workspace 的 session 暫停，再由使用者決定用 filter-repo 改寫並 force push。無此需要則在日後核對時把本 item 以 dropped 封存。
