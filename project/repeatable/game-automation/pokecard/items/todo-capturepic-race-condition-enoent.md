# TODO — `CapturePic()` 本身在共用 Detail 資料夾偶發 Errno 2（No such file or directory），比命名覆蓋更嚴重的證據遺失（2026-09-18發現）

## 發現經過

檢查 2026-09-17 self_pvp 卡住事故（見 [done-capturepic-battle-not-found-overwrite.md](done-capturepic-battle-not-found-overwrite.md)）當晚完整 log 時，額外發現 `PokeCard_2026-09-17_Log.txt` 裡兩筆先前沒注意到的錯誤：

```
20:24:10_CapturePic_CapturePic Error: [Errno 2] No such file or directory: 'D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\Detail\battle_not_found.png'
20:53:46_CapturePic_CapturePic Error: [Errno 2] No such file or directory: 'D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\Detail\battle_not_found.png'
```

`common.py` 的 `CapturePic()`（199-211行）用 `capture(Screen())` 產生暫存截圖，再 `shutil.move` 到 `Detail\` 資料夾，例外時只 `savelog` 記錄訊息、吞掉例外。這兩次觸發時，**連截圖檔案本身都沒有存下來**——比同一份 Contract 已修復的「檔名覆蓋導致證據被取代」更嚴重：這兩次是**完全沒有留下任何畫面證據**，比覆蓋更難排查。

## 跟既有 SOP 的關係

`game-sikulix-template-recapture` SKILL.md 第122行已經記載過同一個共用 `Detail` 資料夾的 race condition（`RebootV4` 24hr常駐監控腳本也會寫入同一資料夾），但既有案例的症狀是 `Errno 13 Permission denied`，且**只在偵察腳本情境見過**。這次是**正式生產腳本 `PokeCard.py` 自己的 `BattleSurrender()` 呼叫**在真實排程中遇到，且錯誤碼是 `Errno 2`（不是13）——同一類共用資料夾寫入衝突，但觸發路徑與症狀都是新案例，值得補進 SOP。

## 待裁示

1. 這兩次 `Errno 2` 的根本原因是否也是 `RebootV4`/其他腳本同時寫入 `Detail` 資料夾（需要進一步查兩個時間點 `RebootV4`/其他遊戲腳本的 log 有沒有同時間寫入動作），或是 Dropbox 同步造成的暫時性檔案不存在。
2. `CapturePic()` 目前吞例外只寫 log、不重試——要不要在共用 `common.py` 加一次簡單重試（例如間隔 0.5 秒重試一次 `shutil.move`），這會影響 Nikke/GF2/GF 三支共用腳本，需要另外評估影響範圍，不能只為 PokeCard 一支腳本的情境改共用檔案。
3. 是否要在 `game-sikulix-template-recapture` SOP 補一個「正式腳本本身也可能遇到這個 race condition，不只偵察腳本」的案例記錄。

本項目前純記錄，未修復，未評估優先順序。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 10-30～12-14 主 log `Errno 2` 0 筆。最後發生日 09-17。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
