# 凌晨日重置後第一次 GetReward 耗時 31～49 分，且逐日增加

建立：2026-12-18 log-review gf（只記錄，未改程式）。

## 現象（log 實測）
- 每天 00:00 後第一次 `GetReward, Use Time`：12-15 35m18（02:53）、12-16 31m00（01:05）、12-17 42m48（01:00）、12-18 46m56（01:01）。其餘時段的 GetReward 多為 1～19 分（12-16 20:17 有一次 49m10）。
- 12-18 該次拆解（00:14:31 開始 → 01:01:27 結束）：`GetReward Daily` 23m11、`GetReward Mail` 7m15、`GetBuyHeart` 1m04、`InfoPointReceive` 3m50、`Search` 4m56、`LivingRoom Data Made` 2m09、`TakeBackSangvisFerri` 1m53、`LimitQuest` 2m37。
- 期間 `BackToTitle` 出現 6 次：6m34、7m42、4m57、3m50 等，並有多次 `RunFlow unknown stage`（00:14、00:32、00:34、00:35、00:46、00:48、00:54）與 2 次 `RunFlow fail: fb`（00:22）。
- 同一輪 12-17 23:24 → 12-18 03:25 的 Round finish 為 241 分。

## 未判定
- 為何每圈 `BackToTitle` 要 3～8 分、`RunFlow unknown stage` 停在哪個畫面：log 沒有對應截圖名稱，尚未查 Detail。
- 逐日增加（31→35→42→47）是否與當日領取項目增多有關：沒有證據。

## 建議（開工時）
1. 先取證：對 00:14～01:01 的 `unknown stage` 時刻，查 Detail 截圖或在 `RunFlow unknown stage` 處補存截圖，確認停在哪個畫面。
2. 再依畫面決定是補樣板圖或補 flow 的 stage；不調 timeout。
