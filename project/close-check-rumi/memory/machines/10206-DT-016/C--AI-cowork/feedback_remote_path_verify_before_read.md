---
name: feedback-remote-path-verify-before-read
description: 遠端 skill/asset 路徑動作前先用 SSH ls 或 find 確認實際位置，不假設 asset-set class table 的 remote 慣例欄一定準
metadata: 
  node_type: memory
  type: feedback
  originSessionId: ec5828b9-8158-4d3e-bf13-f7fe824e25b8
  modified: 2026-08-09T10:02:45.864Z
---

**規則**：對遠端 skill / asset 做 read / write 前，若不 100% 確定路徑，用 SSH `ls` 或 `find` 探一下再動作，不要直接把 asset-set class table 裡的 remote 慣例欄當事實。

**Why**：asset-set v0.2.0 的 class table 對 skill 類寫 `03-skills/skills-manage/<name>/`，但實際 remote 底下至少有 `skills-manage/` 和 `behaviors/` 兩種子分類（可能還有更多）。當時只想到 skills-manage 是主流位置，沒把子分類寫進來。硬把 table 當真會導致：先 read 失敗 → SSH find → 再 read，多兩趟往返（每趟 SSH ~1s + tool overhead）。

**How to apply**：
- 動 remote 前若對路徑有猶豫，先 `ssh ... "find /home/jenkins/claude-skills -type d -name <name>"` 一行搞定
- 熟悉的 skill（本地 MEMORY 有記過的）可以直接動作，不必再探
- 這條和 asset-set CHECKLIST「asset 修改之前有先確認線上有沒有新版」互補：那條是抓 drift，這條是抓「路徑本身找錯」

**根因**：asset-set 的 class table remote 欄過於簡化，未來若能改成「以 `find` 為權威」或列出所有子分類，可移除本條。
