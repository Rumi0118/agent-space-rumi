# 舊 TODO.md 第 131 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 131–135 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] 查 Nikke CapturePic 偶發路徑拼接錯誤**
  原文：
  2026-07-28凌晨04:22、04:30各出現4次`CapturePic Error: [Errno 13] Permission denied`，錯誤訊息裡的檔名疑似把一段完整路徑當成單純檔名拼接進去(例如`042215_D:\Dropbox\Imag.png`這種畸形字串)，研判是某處呼叫`common.CapturePic(item)`時傳入的`item`參數本身含有路徑字元。根因尚未查證(不確定是`RebootV4.py`還是`Nikke.py`哪個呼叫點造成)。發現於「Nikke加速計畫」驗證過程中，跟該計畫本身無關。
  **2026-09-27更新：根因已對照源碼確認**——`libs/utility.sikuli/utility.py`的`img()` helper為了跨bundle路徑需求回傳完整絕對路徑（不是檔名），`RebootRemoteByChrome()`等函式呼叫`common.pic_click(img("xxx.png"), method="wait")`失敗時，自動截圖機制把這個完整路徑當`pic`傳給`CapturePic()`，截斷22字元後產生中間帶`:`的不合法檔名，導致存檔失敗。09-26/09-27兩天共出現42次（比07-28那次的8次規模更大）。已跟PokeCard討論修法方向（建議修`CapturePic()`本身加`os.path.basename()`輸入消毒），詳見`project/repeatable/game-automation/nikke/items/todo-capturepic-permission-denied-fullpath.md`。尚未動手修，等使用者裁決。
