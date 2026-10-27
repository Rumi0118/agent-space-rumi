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
- Auto 定期會議（我是 Host，每月一次）：會議前準備當月會議區塊並提醒與會者、會後整理「會議討論記錄」結論、把 SynoCI 相關議題轉到週五的 SynoCam to SynoCI 會議。每月一檔 `meetings/auto-monthly/<YYYY-MM>.md`，存當月段落與我整理的內容；置頂規則存 `meetings/auto-monthly/pinned.md`
  - 線上文件：https://office.synology.com/oo/r/16XFPdwQk3aBKsamjabk8Ax10LFyLFUU#heading_id=2aSrApGEVf ——新月份在置頂／文件區塊下方最上面；同樣用 synoagentcli `office export` 讀取。匯出檔內含 base64 截圖（約 800 KB），存進 repo 前要拿掉圖片
- SNQ 整組每周報告（週會，每週一 14:00～15:00 @10B101；我是參與者，不是 Host）：從中蒐集指派給我的任務、release 時程與跟我主持的會議有關的提醒，整理進 `STATE.md`。每週一檔 `meetings/snq-weekly/<YYYY-MM-DD>.md`（日期＝週會當天），存該週段落、拿掉截圖
  - 線上文件：https://office.synology.com/oo/r/18oNmx22pyM2N17QyDUaJV5uJSd71Mad ——頂端是常駐資訊（會議時間、時程、各會議 owner），下面每週一段，最新在上，以「==== MM/DD 會議內容結束 ====」分隔；匯出約 1.2 MB，含 base64 截圖

## 作業規則

- 讀取、蒐集資料（本機檔案、synoagentcli 匯出線上文件、WorkPlus 等）可以直接做，不必先問
- 寫回本專案（STATE／items／reports／meetings 等檔案，含 commit／push）可以直接做，不必先問
- 專案以外的內容（Synology Office 的 weekly report、會議記錄，或其他要寫進外部系統／貼回線上文件的內容）：先整理好要寫的內容給使用者看，經使用者確認後才寫入或交給使用者貼上
