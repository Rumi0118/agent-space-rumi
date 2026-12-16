# synology-git-backend 釋放階段（放鎖、放排隊列、merge-ff 收尾）無逾時

來源：2026-12-16 `/project-run todo-sgb-queue-sheet-write-hangs-no-timeout-20261215`。該 run 的 SPEC §12 qs-1 與看門狗只涵蓋「取得排隊與鎖」階段；item 追加發現 5 提到的釋放階段卡住不在其中。

現象：動作做完後 `Complete-SgbQueue`（寫回結果列、放列）與 NAS 鎖釋放各自會呼叫排隊表請求與 ssh，沒有逾時；排隊表或 NAS 連線無回應時，呼叫停在收尾而不印 FAIL。`merge-ff` 收尾同樣。

方向（待 `/project-run` 以目標 SPEC 逐條確認）：釋放階段加與 qs-1 同型的上限與 FAIL 訊息；注意此時動作本身已完成，逾時回報要說明「動作已完成、釋放未完成」，不可回 LOCK_TIMEOUT 誤導重跑。

附帶觀察：取得階段看門狗逾時結束時，排隊表可能留下未關閉的列、NAS 遠端可能留下自己的鎖目錄（600 秒無 heartbeat 後可被接手），由既有的 orphan-rows item 與鎖接手規則處理。
