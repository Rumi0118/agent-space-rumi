---
name: feedback-close-one-shot-ambiguity-ask-before-acting
description: 使用者說「內容搬過去＋標記 (done)」這類話時，claude-skills repo 的 02-project/one-shot/ 有真正的治理程序（04-commands/close-one-shot.md），不能照字面直接做輕量筆記
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 955ea310-0e85-418e-ac43-de3b9bd394a5
  modified: 2026-09-04T01:45:17.820Z
---

在 `/home/jenkins/claude-skills` 這個 repo（synology-git-backend 存取）裡，`02-project/one-shot/<date>-<name>/` 標記 `(done)` 不是隨手加個註記就好——repo 自己定義了 `04-commands/close-one-shot.md`：標記前必須 (1) 依 `CONTRACT.md` §E 核對 outcome→verification→evidence，(2) `PENDING.md` 裡每一項未裁示事項都要有明確 disposition（fix/accept/defer，且可回溯是誰、何時裁示），(3) 才能把資料夾改名成 `(done)YYYYMMDD-<project-name>`（`YYYYMMDD` 是**原始開工日期**，不是收尾當天日期——見 `TAXONOMY.md` 的實際範例 `(done)20260825-skill-registry-migration/`，這點跟 `close-one-shot.md` 文字本身「YYYYMMDD 為完工確認的日期」的措辭矛盾，以 TAXONOMY 的真實案例為準）。

而該目錄的 `PENDING.md` 常常明文寫著「待裁示的事項不可自行選邊處理」——這種情況下使用者說「標記 (done)」可能只是想要一個輕量的搬遷完成註記，也可能是要我正式跑一次上述治理流程（把未裁示項目整批列為 `defer` 也是一種合法 disposition，只要有可回溯的裁示紀錄）。這兩種做法產生的檔案結構、commit 內容完全不同。

**Why**：這次（2026-09-04）使用者收到我點出這個落差後，選了「正式走 close-one-shot 流程」——如果我沒問，直接按字面做「搬內容＋加句註記」，等於繞過了 repo 自己要求的裁示留痕程序。

**How to apply**：在這個 repo 裡看到「(done)」「收尾」「封存」這類字眼時，先讀 `04-commands/close-one-shot.md` 和目標目錄的 `PENDING.md`，確認是否有未裁示項目；如果有，用 AskUserQuestion 列出「正式走治理流程」vs「只做內容備份、不視為正式收尾」兩個選項，不要自己選邊決定，也不要因為使用者說了「(done)」就假設對方要跳過裁示步驟。
