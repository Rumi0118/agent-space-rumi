# TODO — `_claim_all_mail()`真的領完信件，但確認文字10秒內沒被抓到、判定失敗（2026-09-24發現）

## 現況

2026-09-24某輪`RunSelfPVP`，account2於`mail_receive`卡住約13分鐘（16:43:22進入，16:57:00觸發`SECONDARY_TIMEOUT`→`STATUS_EXIT`），整輪因此`daily_reward NOT locked`。使用者事後直接查看遊戲畫面：**信箱確實是空的**——代表信件真的被收完了，不是卡在沒收到、也不是這裡[todo-mail-receive-unswipeable-promo-pack.md](todo-mail-receive-unswipeable-promo-pack.md)記錄過的「橫向滑動促銷包裹」那種手勢操作不了的情況（那個問題的症狀是完全沒有進展；這次至少有一次真的點到「全部領取」）。

## 程式碼與log對照

`_claim_all_mail()`（`PokeCard.py:903-911`）：
```python
def _claim_all_mail():
    if common.pic_click("1782815449048.png", region=region):  # 全部領取
        common.write_log('mail_receive')
    if not region.exists("1778061107345.png", 0):              # 信箱面板的X關閉鈕，確認畫面還在
        return False
    if common.pic_click("1782816052356.png", sec=10, delay=3, region=region):  # 「沒有可領取的道具。」
        return True
    common.pic_click("1778061107345.png", delay=3, region=region)
    return False
```

三張圖已用Read工具實際開啟確認內容（不是憑檔名猜）：
- `1782815449048.png` = 「全部領取」按鈕
- `1778061107345.png` = 一個X關閉鈕（信箱面板本身是否還開著的判斷，不是「有未讀信件」的標記）
- `1782816052356.png` = 「沒有可領取的道具。」——這正是空信箱的正確確認文字

detail log核對9輪重試（16:43:22-16:56:30），每輪都是`run OpenMailPanel`→`run ClaimFreeMail`→`ClaimAllMail fail`，**只有最後一輪（16:56:13）看到`mail_receive`這行log**（代表「全部領取」按鈕真的被點到），但緊接著16:56:30還是判定`ClaimAllMail fail`——16:56:13到16:56:30之間約17秒，其中`pic_click("1782816052356.png", sec=10,...)`只等了10秒去找「沒有可領取的道具」這段文字，沒找到。

## 待查證（尚未確認，不是結論）——已讀過`sikulix-maintain-method`方法論3，不預設是timeout問題

`sikulix-maintain-method`方法論3（2026-09-17使用者明確裁示）：遇到`pic_click`/`region.exists`間歇性失敗，**預設先假設是精準度問題，不是時機問題**；「同一張圖有時成功有時失敗」不能直接跳到「純粹等待時間不夠」這個結論。核對這行呼叫：

```python
common.pic_click("1782816052356.png", sec=10, delay=3, region=region)
```

**這裡沒有設定`similar()`閾值**（用SikuliX預設值），跟這支檔案裡大多數樣板圖呼叫都會明確標`similar(0.80)`不一致——這本身是一個精準度類的可疑點，尚未查證是否為根因。另一個可能性（時機類，但需要直接證據支持才能採信，不能預設）：全部領取可能有收集動畫，10秒內動畫可能還沒播完、畫面還沒切到「沒有可領取的道具」的確認狀態。**兩者都還沒有直接證據，不能先跳到任一個結論。**

## 09-24稍後同一天，另一輪（17:54:57啟動）兩帳號mail_receive都第一次就成功，沒有重演

account1：18:32:00進入，18:32:11成功（只有一次`mail_receive`log，沒有反覆失敗）。account2：18:54:26進入，18:54:37成功。整輪`daily_reward`成功鎖上，`GREEN LIGHT complete run`。**這代表這個症狀不是每次都會發生**，跟`daily_get`那次loading skeleton一樣，是間歇性的，不是每輪必重演。

## 下次重演時該做什麼（照方法論3，不是先調`sec`數字）

1. 趁現場即時截圖：卡住當下（`ClaimAllMail fail`那一刻）截全螢幕，跟現有`1782816052356.png`樣板圖直接比對——文字內容/位置是否一致，還是遊戲畫面此時根本還沒切到這個狀態（支持時機類）、或者切過去了但樣板圖比對不上（支持精準度類：閾值/裁切問題）。
2. 若截圖顯示畫面早就切到「沒有可領取的道具」但比對不上，才考慮補上`similar()`閾值或重新裁圖（走`Skill("game-sikulix-template-recapture")` SOP），不是直接調`sec`。
3. 若截圖顯示畫面真的還沒切換完成（例如收集動畫還在播），才有直接證據支持「等待時間不夠」，這時候才考慮延長`sec`——但即使如此，也要先評估是否有更精準的判斷點（例如動畫開始/結束的視覺訊號）可用，不是無條件加大秒數了事。

## 2026-09-27 第2次重演

account2再次卡在`mail_receive`（約16:56起持續重試，每輪`run OpenMailPanel`→`run ClaimAllMail`→`ClaimAllMail fail`，間隔穩定約90秒），17:10:36觸發`SECONDARY_TIMEOUT`→`STATUS_EXIT`，整輪因此`17:28:01 daily_reward NOT locked`。**這次跟09-24不同**：核對這次重試序列，沒有看到09-24那次唯一一輪出現過的`mail_receive`log（代表「全部領取」按鈕被點到）——這次疑似連按鈕本身都沒點到，不是「點到了但確認文字沒抓到」。這代表這次的症狀可能跟09-24記錄的不是同一個根因，也可能是同一個根因的另一種表現（例如信箱裡根本沒有新信件、`_claim_all_mail()`一開始就進不去），純log無法區分，需要現場截圖才能確認是否為同一問題。未改動待裁示結論。

## 2026-10-01 第3次重演

account2再次卡住（17:02:45起，17:06:12觸發`SECONDARY_TIMEOUT`→`STATUS_EXIT`），這輪`daily_reward NOT locked`。這次核對detail log，17:04:26有出現`mail_receive`log（代表「全部領取」按鈕真的被點到），緊接著17:05:40還有一次`mail_receive get card`——比09-24/09-27兩次都更明確看到「真的有點擊生效」的訊號，但最終還是以`ClaimAllMail fail`收尾。進一步支持09-24記錄的「可能真的點了領取，後面確認步驟沒抓到」這個假設，但依然沒有即時截圖，無法最終定案。

## 待裁示

跟`daily_get`的loading skeleton問題（[todo-dailyget-blank-screen-app-reload.md](todo-dailyget-blank-screen-app-reload.md)）性質類似（都是「真的成功了但確認機制沒抓到」），但函式、樣板圖、卡住位置都不同，不合併討論（方法論5）。已重現3次（09-24、09-27、10-01），三次帳號都是account2，開始有「帳號特有」的跡象但樣本數仍偏少。本項純記錄+程式碼對照，未修復，未評估優先順序，等下次重演時現場截圖才能推進。

## 2026-10-04（遊戲日10-03，10:31–11:29 這輪）未重演

兩帳號 `mail_receive` 皆正常完成（account1 11:10–11:18、account2 11:23 起），`ClaimAllMail fail` 0次、`daily_reward` 11:29:02 鎖上。本項仍是間歇性（09-24、09-27、10-01 各一次，均 account2），這輪沒有新樣本。

## 2026-10-07 重現（第 4 次，account2；`/game-log-review`）

- 21:20～21:34 account2 `mail_receive` 階段 `ClaimAllMail fail` 約 35 次，21:34:31 `mail_receive` 逾時 → `daily_reward NOT locked`；之後 21:34:36 起走條件式 `Reboot.bat`（21:40:04 `CloseRemote fail`、隨後 `OpenRemote ok`）。
- 截圖（已開檔）`213431_account2MRStuck.png`：畫面是**空的禮物盒**（沒有信件可領的狀態）。這與本 item「確認文字沒抓到」的假設方向相反或至少不同——畫面顯示已經沒有可領取內容時，流程仍重複判定失敗，是「信已領完、畫面沒被辨識成『沒有可領取的道具』」，或其他原因，沒有畫面證據區分，依方法論 3 仍待確認是精準度還是流程問題。
- 累計：09-24、09-27、10-01、10-07 共 4 次，**4 次皆 account2**。
- 未動程式。

## 追加（2026-10-19 16:21–18:58 run）
該輪仍有本項 fail 行（17:40–17:47），但 17:47–17:50 兩窗畫面顯示每日任務「已獲得所有報酬」、禮物盒皆空；本項對應的入帳畫面沒有證據，log fail 是否為真失敗未確認。詳見 [todo-run-20261019-selfpvp-daily-run-ebsp-evidence.md](todo-run-20261019-selfpvp-daily-run-ebsp-evidence.md)。

## 追加（2026-10-20 15:12–17:21 run）
**事實**：Detail log 仍有本項 fail 行（mail 7 次；16:24–16:35）；16:30–16:36 兩窗畫面（`163043_account2DRClaim`、`163350_account1DRClaim`、`163612_account1MRDone`）顯示每日任務「已獲得所有報酬」、禮物盒皆「沒有可領取的道具」。這是 10-19 之後的第二次「log fail＋畫面已領完」樣本。程式碼自 10-19 起未變。證據整理見 [todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md](todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md)。
**不能說**：本項對應的入帳是否真的發生（沒有入帳畫面）；fail 行是真失敗還是誤判；`163043` 左窗禮物盒紅點是什麼（沒查）。
**待裁示**：在領取 fail 時加診斷截圖或補一張入帳畫面（程式碼修改；動手前須過 `sikulix-maintain-checklist.md`，尤其群組 3、5，且走 `/project-run`）；沿用上方既有待裁示。

## 追加（2026-10-21 17:32–21:02 run）
**事實**：Detail log 仍有本項 fail 行（mail 12 次；18:47:58–18:52:36）。畫面：`184636_account2DRClaim`（18:46:36）左窗是「獲得道具」彈窗（兩個道具，數量 4、2）、右窗每日任務頁「已獲得所有報酬」且「全部領取」灰；`185238_account1MRDone`（18:52）兩窗禮物盒皆「沒有可領取的道具」。這是 10-19、10-20 之後的第三次「log fail＋畫面已領完」樣本，且第一次看到領取彈窗。程式碼自 10-19 起未變。證據整理見 [todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md](todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md)。
**不能說**：彈窗對應哪一個領取動作；本項對應的入帳是否真的發生（沒有逐項入帳畫面）；fail 行是真失敗還是誤判。
**待裁示**：沿用 10-20 追加的「領取 fail 時補診斷截圖或補入帳畫面」（程式碼修改；動手前須過 `sikulix-maintain-checklist.md` 群組 3、5，且走 `/project-run`）。

## 追加（2026-10-23 16:14–19:32 run；10-24 無樣本）
**事實**：10-23 A 輪 mail_receive timeout 3 次（17:56:29 account1 selfPVP 後 secondary；18:44:48 account1 RunPool；19:32:32 account2 RunPool），Detail ClaimAllMail fail 113 行、ClaimFreeDailyGift fail 7 行。逾時截圖：17:56 右窗禮物盒「沒有可領取的道具。」（與前幾次同型）；18:44 與 19:32 兩張是 **PROMO-B Vol.13 開封動畫畫面**（18:44 那張上面另蓋著 GF2 的 cmd 視窗，是排程器 18:44 觸發 GF2）。10-24 mail_receive timeout 0 次、ClaimAllMail fail 9 行。程式碼此段自 10-19 起未變（未重新核對本日檔案內容）。完整整理見 [todo-run-20261023-24-selfpvp-runpool-stop-friendclick-crd-disconnect.md](todo-run-20261023-24-selfpvp-runpool-stop-friendclick-crd-disconnect.md)。
**不能說**：為何逾時時畫面在開封動畫（是否為領取觸發、或別的流程）沒有證據；不能說 17:56 與另兩次同原因；log fail 是真失敗還是誤判仍未確認。
**待裁示**：沿用 10-20 追加的「領取 fail 時補診斷截圖或入帳畫面」。另新增：判斷 mail_receive 是否完成時要不要把「開封動畫畫面」視為需要處理的畫面（程式碼修改；agent 規則 12 須先允許，且過 sikulix-maintain-checklist.md 群組 3、5，走 /project-run）。

## 追加（2026-10-26 15:48–16:08 account1 `mail_receive` 逾時；10-25 無逾時）
**事實**：10-26 account1 的 `mail_receive` 自 15:54:06 起約 14 分鐘（`SECONDARY_TIMEOUT`）共 34 次 `ClaimAllMail fail`，**全程 `1782815449048.png`（全部領取）一次都沒 Found，沒有 `mail_receive` log 行**，`1782816052356.png`（沒有可領取的道具）也沒 Found；16:08:10 `mail_receive timeout -> STATUS_EXIT`，`daily_reward NOT locked`。同輪 account2 正常（15:52:16、15:53:13 各一行 `mail_receive` 後結束）。16:08:10 截圖 `160810_account1MRStuck.png`：左窗（account1）首頁、右窗（account2）禮物盒空，**沒有 account1 信箱面板當下畫面**。10-25 的 `mail_receive`（17:20:57–17:26:42）10 次 `ClaimAllMail fail` 後有往下走，無逾時。整理見 [todo-run-20261025-26-home-loop-find-games-timeout-mailreceive-timeout.md](todo-run-20261025-26-home-loop-find-games-timeout-mailreceive-timeout.md)。
**不能說**：account1 信箱有沒有信、為何「全部領取」整段沒偵測到（與本檔既有「確認文字沒抓到」「畫面已領完」「開封動畫」三類樣本都不同，樣本太少、無信箱面板畫面）；不能說與 10-23 A 輪 3 次逾時同因。
**待裁示**：沿用本檔上方「待裁示」；新增一點：若要補被動診斷，需能在 `OpenMailPanel` 完成後截到信箱面板；程式碼修改須使用者先允許（規則 12）。
