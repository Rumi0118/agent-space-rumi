# mail_receive 逾時：account1 停在「17,000 張達成！」畫面（11-27 遊戲日，實跑 11-28 12:05）

> 2026-11-28 `/game-log-review pokecard` 新開。與 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md)（包裹滑動畫面）、[home-screen 逾時](todo-selfpvp-mailreceive-timeout-home-screen-20261108.md)（停在首頁）是不同畫面，分開記（規則：一個症狀一個 item）。

## 2026-11-28 /game-log-review pokecard（log `PokeCard_2026-11-27_Log.txt` 12:01–12:06；只記錄，不改程式碼）
### 事實
- account2 的包裹復原（11:57 `pack screen -> recover and retry` → `ExitAPP` → 12:01:45 `EnterGame OPEN 165s`）重啟 MuMu 之後，account1 的 `mail_receive` 從 12:02:03 起每約 1 分鐘重複進入一次（12:02:03、12:03:09、12:04:05、12:05:09），12:05:09 `mail_receive timeout -> recover and retry`，12:05:26 `home timeout -> recover`，12:05:33 `ExitAPP` → `BackTitle recover: close window` → 12:08:43 `EnterGame OPEN 145s`。
- 逾時當下截圖 `120509_account1MRStuck.png`：account1 停在「17,000 張達成！」畫面（里程碑類的全螢幕提示）。
- 12:08:43 重啟後 account1 繼續後面流程，12:20:52 `GREEN LIGHT complete run`；這一次逾時復原讓整輪多花一次 `EnterGame OPEN`（145 秒）加上約 3 分鐘的重複進入。
- 同一輪稍早 11:53:08 account1 的包裹是一次就滑開（`still=0`）。
- grep `17,000`／`17000`／`終身獲得` 於 pokecard 的 items、STATE.md、agent、runtime：0 筆，專案文件過去沒有記過這個畫面（沒有 grep 其他里程碑字樣）。
### 不能說
- 不能說這個畫面是 11:53 開包造成的：只知道時間上先後；log 沒有記錄它是何時出現。
- 不能說 `mail_receive` 沒有任何處理這個畫面的程式碼：這次 review 沒有逐行查 `_claim_all_mail_new` 與 `mail_receive` 對未知彈窗的處理。
- 不能說它會再出現：n=1；也不能說下一個里程碑（數字）的畫面與此相同。
- 不能說已修復：沒有任何修改；逾時走的是復原再試（規則 10 合規），不是跳過。
### 待裁示
- 無（先累積樣本）。判準：下次 `MRStuck` 截圖再出現「達成」類畫面時，再查它是否擋住信箱流程、以及該畫面的關閉方式。
