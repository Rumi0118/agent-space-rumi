# agent-workspace 內他人併發未提交檔案已跳過（r18 收尾同步未納入）

## 現象
r18 收尾同步時，NAS 端 `/home/jenkins/agent-workspace` 仍有非本 session 產生的未提交內容，依「他人併發未提交內容一律不碰」全部跳過，未 commit／stash／reset：
- 已修改：`synocam/synocam-web-ui-autotest/runtime/round-20261017c/watchdog.log`、`round-20261018/watchdog.log`、`round-20261020b/items/todo-b-class-criteria-review.md`、`round-20261021a/items/todo-b-class-criteria-diff-r16-vs-todo.md`
- 未追蹤：`round-20261018c/__pycache__/`、`round-20261019/__pycache__/`、`round-20261019/ci.pid`、`round-20261019/watchdog.log`、`round-20261019b/rc/`、`round-20261019c/ci.pid`、`round-20261019c/synoci_run36.log` 等（本輪尚有其他列於 git status 的相同類型檔案）
判斷依據：路徑屬 r15～r17 舊輪次（非 r18 round-20261021b），內容由先前 session 產生，歸屬無法由 git log 對應；r18 本 session 寫的檔案（REPORT、rc/、agent 文件）已 commit 並 push（本 repo HEAD 5c8b868c＝上游）。

## 為什麼 agent 不能直接處理
無法確認這些檔案的作者 session 是否已結束、內容是否完整（可能是更早輪次留下的 CI 產物）；規則要求判不準視為可能還在寫。

## 建議下一步
使用者或原作者 session 確認：`__pycache__`、`ci.pid` 屬可丟棄產物 → 加入 .gitignore 或刪除；watchdog.log／synoci_run36.log／todo-b-* 為有價值紀錄 → 由原輪次的收尾 commit。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
```
