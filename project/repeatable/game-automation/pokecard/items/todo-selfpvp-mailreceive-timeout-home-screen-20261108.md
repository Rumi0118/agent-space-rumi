# SelfPVP 階段 mail_receive 逾時 14 分鐘、兩個視窗都停在主畫面（2026-11-08）

## 2026-11-08 /game-log-review 建立
### 事實
- 11-08 18:25 啟動的那一輪，`RunSelfPVP(win_target=5)` 打完 5/5（約 56 分鐘）後進入收尾鏈。約 20:06 起兩個帳號都在 `mail_receive`，等了整整 14 分鐘：
  - `20:19:51_account1 mail_receive timeout -> STATUS_EXIT`，截圖 `201951_account1MRStuck.png`：畫面是遊戲主畫面（HOME），沒有信箱面板，也沒有宣傳包裹。
  - `20:20:44` account2 同樣逾時，截圖 `202044_account2MRStuck.png`：同樣是 HOME。
  - `20:20:46_RunSelfPVP: secondary phase timed out for ['account2', 'account1'] -> daily_reward NOT locked`。之後走 Reboot.bat，接著進 `RunPoolNew`。
- 這個點是本輪**第一個停止前進的點**：此前每個功能都有推進；此後的 BackTitle／Reboot 循環只算救援，不逐段列。
- 與 [todo-mail-receive-unswipeable-promo-pack.md](todo-mail-receive-unswipeable-promo-pack.md) 不同：該 item 的截圖停在要滑動開封的宣傳包裹；這兩張是 HOME，沒有包裹。
- 與 [done-mailreceive-claimallmail-confirm-not-found.md](done-mailreceive-claimallmail-confirm-not-found.md)／[todo-run-20261025-26-home-loop-find-games-timeout-mailreceive-timeout.md](todo-run-20261025-26-home-loop-find-games-timeout-mailreceive-timeout.md) 的 HOME 變體畫面類似，但本次**沒有逐行比對**是不是同一個失敗點（沒有查 `ClaimAllMail` 一類標籤：本輪主 log 中這類行數為 0）。
### 不能說
- 不能說原因（信箱真的空、開信箱的點擊沒生效、被別的畫面蓋住又自己消失，都沒證據）。
- 不能說跟同輪稍後 RunPoolNew 的宣傳包裹逾時有關；只是同一個 run 內獨立發生。
- 不能說 `daily_reward NOT locked` 造成了什麼後續影響（沒查）。
### 待裁示
- 要不要把這個點拆出來走 `/game-fix`：目前缺的證據是「`mail_receive` 在 HOME 上實際做了哪些動作」。候選：只加 `#DBG` 截圖（不新增動作）蒐集下一次。
## 裁示結果(2026-11-08)
- 問題:SelfPVP 後兩帳號領信在 HOME 空等 14 分鐘逾時,不知道實際做了什麼。使用者選「先加截圖偵測(Recommended)」→ 決定:fix(只加截圖的 `#DBG`,不新增動作／函式／fallback),之後走 `/game-fix` 處理;本 review 未動程式碼。`待裁示` 已裁示。
## 裁示結果(2026-11-09,item 狀態盤點)
- 使用者選「首頁領信逾時:加截圖」→ 決定:沿用 11-08 裁示(只加 #DBG 截圖,不新增動作／函式／fallback),本輪走 /game-fix。本次只記錄,尚未動程式碼;依序走 /game-fix,每個 item 各自一輪,不合併。

## 2026-11-09 /game-fix 追加（第 2 輪：加 #DBG 截圖，已 live 驗證截圖機制；原因未證）
### 事實
- 快照沿用 `D:\GameKnownGood\PokeCard\2026-11-09_1207\`（改動前 PokeCard.py 與其逐字相同）。
- 改動（只加截圖，無新動作／函式／fallback）：`mail_receive` 內 `_open_mail_panel` 開頭與結尾各加一行 `CapturePic`（`MRDbgPre`／`MRDbgPost`，每次腳本啟動只截前 3 次呼叫；`CapturePic` 會把標籤截成 8 字，所以檔名是 `..MRDbgPr.png`／`..MRDbgPo.png`，靠時間戳區分輪次）。`acc["mrdbg"]` 為計數用。加上既有的 `MRStuck`（逾時截圖），逾時時可看到「開頭 3 次」與「最後狀態」。位置：PokeCard.py 約 1184、1185、1196 行（`#DBG`）。
- 單跑驗證（臨時驅動、只跑 account1，已移除）：12:35:45 `MRDbgPr`／12:35:56 `MRDbgPo` 截圖產生；**第 1 輪 `mail_receive` 回傳 False**（12:35:58），**畫面在點完之後仍是首頁**（右上信封圖示在、信箱面板沒開）；第 2 輪（12:36:00 起）`mail_receive` 回傳 True、領信完成。證據截圖：`items/evidence/mailreceive_home_after_open_click_20261109.png`。
- 收尾：ExitAPP／CloseRemote 已走、鎖已刪、無自己留下的 java；臨時驅動已移除，PokeCard.py 與快照差異只剩上述 3 行 `#DBG`；其餘測試截圖已清。
### 不能說
- 不能說 11-08 的 14 分鐘逾時就是這個原因：這次第 1 輪開信箱沒開，第 2 輪就開了，只證明「開信箱的點擊有時第一輪沒生效」，不證明它在 11-08 持續失敗 14 分鐘。
- 不能說點擊為什麼沒生效（沒點到、點到但動畫未載入、被別的畫面蓋住，皆無證據）。
- 不能說問題已修復——這輪只是加偵測，行為沒改。
### 待裁示
- 無新增。`#DBG` 保留理由：等下次 `mail_receive` 在首頁逾時時，看 `MRDbgPr`／`MRDbgPo`／`MRStuck` 三組截圖定因；定因後移除 `#DBG`。
