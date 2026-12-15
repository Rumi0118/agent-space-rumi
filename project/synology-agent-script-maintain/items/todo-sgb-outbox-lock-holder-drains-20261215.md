# outbox 改成「誰先拿到鎖誰消化」，不留專用 session

來源：2026-12-15，接在 `done-sgb-async-publish-outbox-single-drainer-20261215`（sgb v2.40.0）之後。使用者原話：

> 這個實務上我怎麼呼叫還是他會自己處理
> 還要考慮現在會有很多台電腦會登記
> 也不一定哪一台電腦會有那個處理的 session
> 這些都要考量進去
> 不然就是第一個開始處理持鎖的就是負責消化的 session
> 一直消化到沒有東西消化再處理
> 幫我規畫一下這樣的作法可不可行
> 好 建成 item 並用 /project-run 執行

## 現象

v2.40.0 的 `outbox-submit` 和 `outbox-drain` 都要手動呼叫：沒有排程、hook 或常駐程式觸發消化，一般 `publish` 也沒有預設走 submit；多台電腦登記時，也不一定有哪台有專門的消化 session。

## 規畫（2026-12-15，已通過 simply-check）

1. `outbox-drain` 改成迴圈：處理完目前 pending 的列後重查表格，直到沒有 pending 才放鎖。
2. `outbox-submit` 登記後只試一次取鎖（鎖逾時 0 秒）：拿到就當 drainer 消化到空；拿不到（有人持鎖）就回 pending 並立即結束。
3. 持鎖者放鎖後再查一次表格，還有 pending 就再試取鎖（補上「試鎖失敗發生在放鎖之前」的競態，不用輪詢）。

已查證：bundle 在 NAS `/tmp`、排隊表共用，`outbox-drain` 只用 ssh，不需要本機 clone，任何一台電腦都能消化別台登記的列；NAS 鎖逾時 0 秒只試一次（讀程式碼推斷，需實測）。drainer 中途當掉時，鎖約 600 秒後失效，已 push 的列下次被判定已在上游，直接標 done。

限制：submit 拿不到鎖時不等結果；持鎖者當掉時，pending 的列要等下一次有人 submit 或 drain 才會被處理。

這會改到 SPEC §11：ob-1 現在寫「不取 NAS 鎖」、ob-2 寫「只有一個專門的處理者」，都要改寫，並逐條問使用者確認（`/project-run` 開始前）。使用者這輪的原話也要逐字補進 `skill/synology-git-backend/USER-PROMPT.md`。

## State Tracker

- 目前步驟：待辦，尚未開始。
