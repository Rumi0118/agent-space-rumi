# `CapturePic()` 拋 `PermissionError`——失敗診斷截圖機制本身壞掉

**狀態**：fix（已修復並 commit＋push，2026-09-28；**2026-09-29 這兩天觸發前提本身沒發生，無法驗證**，見文末）
**發現日期**：2026-07-28（`TODO.md` 首次記錄，當時根因未查）／2026-09-27（本專案重新發現＋根因對照源碼確認）／2026-09-28（修復）

## 2026-09-29 驗證結果（`plans/nikke-log-review-round2-efficiency` Contract O1）

用 `game-log-query.ps1 -Action search -Pattern "CapturePic Error|Permission denied"` 核對 09-28／09-29 兩天，0 筆命中——但進一步查證發現這個修復的**觸發前提本身這兩天也沒有發生**：`-Pattern "RunCMD Fail|RebootRemoteByChrome"` 同樣 0 筆命中（對照 [[done-rebootremotebychrome-runcmd-cmdwindow-investigation]] 09-26/09-27 曾一天 52 次的規模）。也就是說這兩天沒有 `RunCMD Fail`/`RebootRemoteByChrome` 這類會經過 `utility.sikuli` 的 `img()` 完整路徑呼叫 `pic_click(method="wait")` 的場景，`CapturePic()` 的消毒邏輯根本沒有機會被餵進路徑類字串來驗證。**這兩天無法驗證這個修復是否生效**，跟「已驗證正常」是兩回事，不要混為一談；也連帶是好消息——這兩天沒有出現 09-26/27 那種高頻 `RebootRemoteByChrome` 觸發，維持「已實作並部署，等下次真的觸發時查 log」的狀態。

## 2026-09-28 修復（共用檔案，已跟 PokeCard/GF2 知會）

`libs/common.py` 的 `CapturePic(item)` 加了輸入消毒：`item` 若含底線，以第一個 `_` 切開成「時間戳前綴」跟「剩餘部分」，只對剩餘部分取 `os.path.basename()` 再重新組合，才截斷 22 字元；不含底線則整段取 `basename()`。

**跟 PokeCard 原提案的差異（有主動微調，非照單全收）**：PokeCard 建議直接對整個 `item` 做 `os.path.basename()`。查證後發現這樣會把「時間戳前綴」也一併吃掉——因為 Windows `basename()` 是取最後一個路徑分隔字元之後的內容，若 `item` 是 `"050103_D:\...\1767841388816.png"`，整段 `basename()` 會回傳 `"1767841388816.png"`，前面的 `050103_` 時間戳直接消失，導致**同一天同一張圖多次失敗時，截圖檔案會互相覆蓋**（只留得住最後一次）。改成先切出時間戳前綴再對剩餘部分取 basename，可以同時解決「不合法檔名」跟「同名覆蓋」兩個問題。對現有所有純檔名呼叫（`item` 本身就是 `"HHMMSS_檔名.png"`，`basename(檔名.png)`還是原樣）維持 no-op，行為不變。

commit `69a2443`（`game-automation` repo，已 push origin+nas，跟 F15/F14 分開一個 commit，因為是共用檔案）。已依 `commands/game-shared-change-guard.md` §A 用 `ListAgents` 確認 PokeCard/GF2 當時都在忙、來不及先問，改完立刻主動通知兩邊 commit hash 跟實際 diff（含上面提到跟原提案的差異）。

**尚未驗證**：這個修法只在 `pic_click(method="wait"/"find")` 透過 `utility.sikuli` 的 `img()` 呼叫失敗時才會觸發，還沒有真實案例走過新程式碼，只能說「已實作並部署，等下次真的觸發時查 log 確認截圖存檔成功、檔名符合預期格式」。

## 2026-09-27 補充：這不是新 bug，`TODO.md` 兩個月前就記過

查證時沒有先搜尋既有 `TODO.md`/專案記錄，直接把這次的觀察當成新發現處理——事後才發現 `workflow-backup/TODO.md`「查 Nikke CapturePic 偶發路徑拼接錯誤」這條，**2026-07-28 凌晨 04:22、04:30 各出現 4 次同款 `PermissionError`（畸形檔名例子`042215_D:\Dropbox\Imag.png`，跟這次的`050103_D:\Dropbox\Imag.png`如出一轍），當時就正確懷疑「某處呼叫`common.CapturePic(item)`傳入的`item`本身含路徑字元」，但根因未查證，開了 TODO 後兩個月都沒人接手**。這次的根因追蹤（見下方）等於是把那條擱置兩個月的 TODO 補完，已回頭更新 `TODO.md` 該條記錄。已更新的規模對照：07-28 那次 8 筆（一天內兩個時段各4次），這次 09-26/09-27 共 42 筆——同一個 bug，規模隨 `RunCMD Fail`/`RebootRemoteByChrome` 觸發頻率上升而放大（見 [[done-rebootremotebychrome-runcmd-cmdwindow-investigation]]）。

## 內容

09-27 log 出現 **36 筆**、09-26 log 出現 **6 筆**這樣的錯誤（`game-log-query.ps1 -Action summary` 判定為「Real errors」，不是 pic_click 的 Not Found/Failed 噪音）：

```
05:01:02_CapturePic_CapturePic Error: [Errno 13] Permission denied: 'D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\Detail\050101_D:\Dropbox\Imag.png'
05:01:01_[pic_click][wait][05:01:01] Failed: D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\libs\utility.sikuli\1767841388816.png
```

**現象**：每次都是先有一筆 `pic_click(method="wait") Failed`，緊接著下一行就是 `CapturePic Error`。異常點在於：失敗的 pic_click 目標是用**完整絕對路徑**記錄的（`D:\Dropbox\...\libs\utility.sikuli\1767841388816.png`），跟本專案其他多數 pic_click Failed 記錄只寫**檔名**（例如 `1753454920453.png`）的格式不一樣——這條路徑本身指向 `libs/utility.sikuli/`，不是 `Nikke.sikuli` 自己的樣板圖夾。

**根因（已對照 `libs/utility.sikuli/utility.py` 源碼確認，非推測）**：`utility.py:132-135`（`RebootRemoteByChrome()`）呼叫 `common.pic_click(img("1767841373487.png"), method="wait", delay=5)` 這類寫法——`img()` 是 `utility.sikuli` 自己的 helper，因為這些樣板圖存在 `utility.sikuli` 自己的 bundle 資料夾（跟 `Nikke.sikuli` 不同資料夾），`img()` 必須回傳**完整絕對路徑**（例如 `D:\Dropbox\...\libs\utility.sikuli\1767841373487.png`）才能跨 bundle 找到圖，這點跟 Nikke.py 自己直接寫檔名（例如 `"1753454920453.png"`，在自己 bundle 內找）不同。`common.py` 的 `method="wait"` 失敗時（`sikulix-maintain-method` 方法論4 記錄的自動截圖機制）呼叫 `CapturePic("{}_{}".format(HHMMSS, pic))`，這裡的 `pic` 就是 `img()` 回傳的完整路徑，`CapturePic()` 再截斷到前 22 個字元存檔，產生類似 `050103_D:\Dropbox\Imag`（22 字元）這種中間帶 `:` 的不合法檔名，Windows 建立檔案失敗，Python 端表現成 `PermissionError`（Errno 13）。**這個 bug 只會發生在透過 `utility.sikuli` 的 `img()` 包裝呼叫 `pic_click(method="wait"/"find")` 的地方**（`RunCMD`/`CloseRemote`/`OpenRemote`/`RebootRemote`/`RebootRemoteByChrome`），Nikke.py 自己直接用檔名呼叫的其餘上千處 pic_click 不受影響——這也是為什麼這個方法論4上線（2026-09-17）之後才第一次在這個特定路徑被踩到。

**跟既有已知問題的關聯（已確認同一段程式碼路徑，非巧合並列）**：這個 bug 的觸發現場（`RebootRemoteByChrome()`）本身就是 `game-sikulix-index` SKILL 記載的既有已知問題「`RunCMD`/`utility.py:105` 依賴遠端預先開好的 CMD 視窗，重開機後不會自動回來，`RunCMD Fail` 反覆發生」的下游後果——詳細追蹤與規模量測見 [[done-rebootremotebychrome-runcmd-cmdwindow-investigation]]（09-26 觸發 16 次、09-27 觸發 52 次，每次固定燒 5 分鐘睡眠），這兩個項目是同一次呼叫鏈的兩個不同症狀（一個是效率問題，一個是這裡記錄的截圖失敗 bug），彼此獨立記錄但可以互相參照根因。

**跟 [[todo-2026-09-26-27-runs-incomplete]] 的關係**：這批錯誤發生的時間窗，剛好落在 09-26 01:39:37 開始、疑似未正常結束的那輪 run 裡（該輪橫跨到 09-27 的 log 檔）。**這次剛好同一輪 run 裡先後發生，沒有直接證據證明 `CapturePic` 錯誤導致了這輪 run 沒有正常結束，先分開記錄，不假設因果關係。**

## 討論紀錄（2026-09-27，PokeCard 回覆，雙方都未動手）

PokeCard **建議修在 `CapturePic()` 本身，不是呼叫端**。理由：`CapturePic()` 是 Nikke/GF2/PokeCard 共用的檔名產生函式，目前所有其他呼叫點傳的都是短檔名，這次是 `img()` 為了跨 bundle 路徑需求第一次餵進一個完整路徑——「呼叫者可能傳路徑」這件事本來就是 `CapturePic()` 該預期、該擋下的邊界情況，不該假設每個呼叫端都會記得先處理過。只在 `utility.py` 端改傳短標籤，只解決這一個呼叫點，未來任何其他呼叫（現在或以後，三支腳本都算）只要不小心傳了路徑類字串，一樣會炸。

具體做法（PokeCard 提議）：`CapturePic()` 收到 `item` 參數時先做 `os.path.basename(item)` 再截斷 22 字元——對現有所有純檔名呼叫是 no-op（`basename` of a filename = itself），不影響任何既有行為，只防禦這一種新輸入型態。PokeCard 定性為「輸入端消毒，不是行為變更，風險很低」。

## 待辦（討論階段，不要動手修，交由使用者裁決）

1. 是否採用 PokeCard 的建議（修 `CapturePic()` 本身、`os.path.basename()` 消毒）——這個修法會動到三支腳本共用的 `common.py`，照 `commands/game-shared-change-guard.md` 屬於跨專案改動，即使雙方都同意方向，正式動手前仍要走協作檢查
2. 這個錯誤的直接後果：**失敗當下的診斷截圖沒有存成功**，等於這類失敗發生時反而失去了最需要的畫面證據，值得提高優先度
3. 跟 [[done-rebootremotebychrome-runcmd-cmdwindow-investigation]] 是同一段程式碼路徑的兩個症狀，若那邊決定往「主動輪詢真實訊號」的方向改 `RebootRemoteByChrome()`，這裡的 bug 觸發場景可能會連帶減少（但不是修這個 bug 的理由，兩者仍分開判斷、分開修）
