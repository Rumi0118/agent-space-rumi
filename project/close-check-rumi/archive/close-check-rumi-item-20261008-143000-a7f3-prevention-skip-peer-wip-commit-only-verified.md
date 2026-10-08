# item：【預防方向】步驟 2 只 commit 確認沒問題的檔案，別的 session 可能還在寫的一律跳過

**優先權**：高

來源：2026-10-08 逐條處理 items/ 時，彙整 item 68、70、73、75、77、79、81、82、89、98（agent-workspace NAS 樹他人併發 WIP）的共同根因。使用者裁示原話：「別的 session 很可能還在寫，就跳過，只 commit 確認沒問題的檔案就好」。

## 現象

步驟 2 舊規則以「近 30 分鐘」時間門檻判斷 live peer，並對超過門檻的未提交異動整批 commit，曾替他人 commit 未完成檔案（item 75／82 的 68e2572），事後需 revert；`pull --rebase` 的 autostash 也會動到他人 WIP。

## 為什麼 agent 不能直接處理

修改 `commands/close-check-rumi.md` 是 governed asset，需走治理流程；規則取捨（時間門檻 vs 逐檔確認）已由使用者裁示。

## 建議下一步

見 Contract／Plan。

## Contract

範圍：`commands/close-check-rumi.md` 步驟 2；以及上列十條 item 的結案。

驗收條件：
1. 步驟 2 不再以固定分鐘數作為唯一判準；改為逐檔判斷，只有「確認沒問題」（本 session 自己寫的，或能對應出作者 session 已結束且內容完整）的檔案才可 commit。
2. 規則明文：別的 session 很可能還在寫的檔案（近期 mtime、他機近期 commit、相關程序仍在執行、無法確認歸屬）一律跳過——不 commit、不 push 該檔案、不 stash／checkout／reset、不 `pull --rebase`；只記錄並依步驟 5 落地待辦；判定不到視為可能還在寫。
3. 「NAS 端有未提交異動 → 直接原生 commit」一條改為只 commit 已確認檔案（`--only -- <paths>`），與驗收 2 不矛盾。
4. 「三層全乾淨才算完成」一條對被跳過的他人 WIP 有明文例外。
5. item 68、70、73、75、77、79、81、82、89、98 已封存到 archive/，STATE.md 列附 evidence；本 item 亦封存。
6. `check-state-items-consistency.ps1 -ProjectPath project/close-check-rumi` rc=0。

## Plan

Tier 1（改 governed command）。單一 branch：以 python 在 NAS 樹對 `close-check-rumi.md` 做三處精確字串替換（live peer 條、直接 commit 條、完成條件條），再 STATE／封存。QA 以 qa-coverage-verifier 對照 Contract。

## State Tracker

- 目前階段：Contract/Plan 已寫
- 下一步：Execute
