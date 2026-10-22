---
kind: project
---

# todo-report

## 目標

- 我手上的工作待辦都記在這裡，每件事的狀態（進行中／完成／放棄）查得到，不會漏掉或重複追
- 每週 weekly report 能直接從這裡已完成與進行中的事項整理出來，不必每週從頭回想
- 整理好的 weekly report 內容能直接貼回線上的 weekly report 文件，格式與既有週次一致

## 範圍

- 待辦事項：項目少時直接寫在 `STATE.md`；變多或單件內容變長時，一件一檔放 `items/todo-<slug>.md`，完成後搬到 `archive/`
- Weekly report：每週一檔 `reports/<YYYY>-WK<nn>.md`，週次沿用線上文件自己的 `WKnn[MM/DD~MM/DD]` 編號（不是 ISO 週）；內容由本週完成／進行中的待辦整理而來，段落與線上文件相同：Bug Status／Completed Task／Ongoing Task／Future Plan／心得與分享／Others Note
- 線上 weekly report 文件（Synology Office）：https://office.synology.com/oo/r/16StZhR6bze5j8VLapZFkjvJqkWwPDil#heading_id=E3uk8VfMDo ——新週次在文件最上方；讀取用 synoagentcli（見 `agent-knowledge/synology-office/synoagentcli`）：
  `synoagentcli office export --link-id <上方 URL> --format md -o <本機暫存路徑>`
  全文含全年歷史（數百 KB），只把需要的週次段落存進 `reports/`，不存整份匯出檔；寫回線上文件由使用者貼上
