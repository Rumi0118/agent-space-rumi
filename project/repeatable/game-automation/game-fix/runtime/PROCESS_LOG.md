# PROCESS_LOG — game-fix 專案

## 2026-11-22
- simply-check 四輪；逐條詢問使用者並套用第 9–31 條裁示；建立本專案目錄。詳見 skills/game-fix/history/PROCESS_LOG.md 與 CHANGELOG.md。
- 收回「能刪的一次刪完」、還原被誤改的 references 與 SKILL 規則 12；建立 SPEC 三檔並切開邊界；刪除 game-fix-maintain-check（先封存 OldData、cmp 核對），四項檢查寫入 SPEC-game-fix.md 第 4 節；對 game-fix 重跑 /simply-check（結果見 todo-simply-check-not-passed-20261122.md）。

## 已知環境雷（2026-11-22 自 skill `fix-flow-details.md` 搬入；使用者裁示「搬到專案記錄」）

- 遠端機 CMD 視窗不在 → `RunCMD Fail:…nikke_launcher_hmt.exe` 每約 80 秒一筆，`BackTitle` 15 分鐘 `WhileForceBreak` 後再循環；2026-10-18 10:22～11:27 實例，11:28 自行恢復。
- 使用者正在用電腦時，遠端畫面不可用：`OpenRemote wait fail` 後 `BackTitle` 反覆 `RunCMD Fail`（2026-10-23 13:21～13:38）；要等使用者說可以跑再啟動，並先結束行程與刪鎖。
- 監控迴圈只能比對「本輪啟動時間之後」的 log 行；比對整個檔頭會被舊的 `RunCMD Fail`／`Exception` 誤觸發而提早結束。
- PowerShell 用 `Start-Process cmd -ArgumentList` 時，參數要先組成單一字串變數（含重導向路徑），拆成多段會報 `PositionalParameterNotFound`。
- 單跑期間持有 `RemoteRun_lock.txt`，GF2／Ankulua 等其他 session 會被擋；跑太久時其他 session 會來問，要回覆。
- 殺掉持鎖的 `java -r` 會留下孤兒 `RemoteRun_lock.txt`，之後每次排程都卡住：同一個動作內處理鎖，並回報 java 清單＋鎖＋等待者。
- Bash 工具壞掉時用 PowerShell／Read／Grep／Edit。
- Jython 裡用 `java.util.Arrays.equals` 比兩次 `getRGB` 截圖，內容相同也回 `False`（比的是物件本身）；要比內容用 `a == b`／`a != b`（2026-12-05 實測，起因 Nikke Balalink 單跑在 404 頁空轉約 11 分鐘）。
- 刪 `Game` 資料夾下的測試檔（含 `0AutoLog\Detail\` 截圖）要 `D:` 與 `R:\CloudData\ImageShare\Dropbox\Game\` 兩邊都刪，只刪本機會被 `game-scheduler.ps1` 的 Pull 拉回（2026-12-05 再次發生；細節見 pokecard `runtime/OPERATION-DETAILS.md`）。
- Edit 工具會把 `Nikke.py` 裡原有的 CRLF 行改成 LF（該檔混用換行）：改完要比對 CR 行數是否與快照相同。

## sop-template-recapture 版本沿革與 TODO（2026-11-22 使用者答「存到專案」，自 skill 搬入；原為 agent 所寫，非使用者原話）

## 版本沿革

> **狀態：v0.2.0。2026-07-29 補充三件 NIKKE 問題（`MissionSpe()` 樣板重抓/誤點修復、`Balalink()` 登入 session 過期）處理過程中發現的通用經驗：§1 執行偵察腳本的地雷、§1 避開 CapturePic race condition 的做法、新增 §4.5 未知彈窗排查、§6.3 新增第三種裁圖失效模式（鄰近元素誤點）。v0.1.0 從 `game-sikulix-limited-event-recapture` v0.2.0 抽出通用機制部分建立，用 NIKKE `Balalink()` 當作第一個非限時活動案例驗證過一輪。**

## TODO（尚未實測，之後補上）

1. **GF2.py 的對應版本**：GF2.py 是否有跟 `Balalink()` 類似的、操作本機瀏覽器的常態功能，還沒探勘。遇到時另外走一次本 SOP。
2. **§6.5 的驗證腳本 helper 化**：目前每次都要手動複製骨架改檔名，如果這個模式之後重複用超過 2-3 次，可以考慮做成 work-script 固定工具。

## sop-template-recapture 做法段落（2026-11-22 使用者答「搬到專案記錄（建議）」，自 skill 搬入；原為 agent 所寫，非使用者原話）

## 背景知識：為什麼不能直接跑正式腳本去截圖

`Nikke.py`/`GF2.py` 的最下面是**沒有 `if __name__=="__main__"` 保護的裸執行 try/finally 區塊**，只要 `import Nikke` 就會把整套生產流程（`FrontlineBase()`、`PVP()`...一路到 `Ending()`）**整個真的跑一次**。不能圖方便直接 import 正式檔案來借用裡面的函式。

正確做法：**把需要的函式手動複製一份**到一次性的偵察腳本裡（例如 `EnterGame()`/`LoginCheck()`/`BackTitle()`/`GetRewardClick()`/`CloseLevelUpBuy()`/`ExitAPP()`，這是 `Nikke.py` 裡把遊戲帶到「首頁/大廳」這個已知安全狀態、以及安全關閉遊戲的成套函式），只把內部的本地 `savelog(...)` 呼叫換成 `common.savelog(...)`（因為本地 `savelog` 依賴 `Nikke.py` 自己的 `fileName`/`LogFile` 全域變數，偵察腳本沒有），其餘邏輯**逐字保留**，降低跟正式行為分歧的風險。

**⚠️ 注意**：這些函式是手動複製、不是即時引用，`Nikke.py` 以後改了這幾個函式本體，這份複製會跟著過期。每次要用之前，先重新對照一次 `Nikke.py` 目前的 `EnterGame()`/`BackTitle()`/`ExitAPP()`，不要盲目信任舊拷貝。`GF2.py` 會有自己對應的「回首頁」/「登入」/「安全關閉」函式，名稱可能不同，要另外去 `GF2.py` 裡找。

**如果目標不是遊戲本身、而是遊戲腳本操作的本機瀏覽器頁面**（例如 `Balalink()` 開的 blablalink.com），這條限制不適用——本機 Chrome 是獨立行程，不會把整個 `Nikke.py` 生產流程跑一次，可以直接用 PowerShell 打開瀏覽器操作（見 §1b）。

### 1. 建一次性偵察腳本（遠端遊戲畫面情境）

在 `Sikulix-new\` 底下建 `<Name>.sikuli\<Name>.py`（例如 `NikkeCap2.sikuli`，名稱只要不撞到正式腳本即可），固定骨架：

```python
try:
    import os, time, sys
    sys.path.append(r"D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\libs")
    import common
    sys.path.append(r"D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\libs\utility.sikuli")
    import utility
    from sikuli import *
except Exception as e:
    import traceback
    print("Import Error: " + str(e)); traceback.print_exc()

BasePath = r"D:\Dropbox\ImageShare\Dropbox\Game"
common.init_paths(BasePath, "<Name>", reset_hour=4)
addImagePath(r"D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli")
# ↑ 因為下面複製過來的函式引用的圖片實際存在 Nikke.sikuli 資料夾，
#   不是這個偵察腳本自己的資料夾，要手動加路徑讓 SikuliX 找得到，不然要整包複製圖片很麻煩。

# ---- 從 Nikke.py 複製過來的精簡版 EnterGame/LoginCheck/BackTitle/GetRewardClick/CloseLevelUpBuy/ExitAPP ----
def LoginCheck(): ...
def EnterGame(): ...
def GetRewardClick(): ...
def CloseLevelUpBuy(): ...
def BackTitle(): ...
def ExitAPP(): ...

# ---- 實際執行 ----
semaphore_file = os.path.join(common.LogPath, "RemoteRun_lock.txt")
common.Semaphore(semaphore_file, "wait")
common.Semaphore(semaphore_file, "lock")
try:
    BackTitle()          # 把遊戲帶到首頁/大廳這個已知狀態
    wait(2)
    common.CapturePic("<前綴>_" + time.strftime("%H%M%S"))
    # ...後續導航+截圖步驟，見下方「導航技巧」...
    ExitAPP()             # 安全關閉遊戲+CloseRemote
finally:
    common.Semaphore(semaphore_file, "release")
```

用 `game-sikulix-skl-deploy` 同一套 `Compress-Archive` 方式打包成 `.skl`，配 `.bat`（`cd /d` 開頭）用 `runsikulix.cmd -r <Name>.skl` 執行，`*> <log路徑>` 存 log，跑完到 `Ankulua\0AutoLog\Detail\` 撈截圖，用 `Read` 工具直接看圖判斷下一步。

**⚠️ 實際執行這支 `.bat` 時的地雷（2026-07-29 新增）**：

1. **不要用 Bash 工具呼叫 `cmd.exe /c`**——Git Bash/MSYS 會把 `/c` 這類單字母 flag 誤判成路徑轉換，導致 `cmd.exe /c "xxx.bat"` 實際變成用引數呼叫一個空的互動式 `cmd.exe`（只印出版本 banner，`.bat` 完全沒被執行，卻不會報錯，容易誤以為跑完了）。一律改用 **PowerShell 工具**呼叫。
2. **`cd` 不會跨磁碟機切換**——如果目前 cwd 在 `C:\` 而目標在 `D:\`，`.bat` 裡的 `cd D:\Dropbox\...\SKL\`（沒加 `/d`）不會真的切過去，後面 `runsikulix.cmd` 會因為「找不到指令」失敗（`'runsikulix.cmd' is not recognized`）。正確做法：用 PowerShell 的 `Set-Location` 先切到 `SKL` 資料夾，**在同一個 PowerShell 呼叫裡**接著呼叫 `runsikulix.cmd`（用絕對路徑，不要只寫檔名），例如：
   ```powershell
   Set-Location "D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\SKL"
   cmd.exe /c "D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd -r <Name>.skl" *> <log路徑>
   ```
   用 `run_in_background: true` 執行（遊戲導航通常要跑好幾分鐘），不要同步等待卡住整個對話。
3. **stdout 有 buffering，看 log 行數判斷進度不可靠**——SikuliX/Jython 的 `print`/`savelog` 輸出經過 `*>` 重導向後不是即時 flush，log 檔可能停在同一行數好幾分鐘（即使腳本仍在正常執行），不要因此判斷腳本卡住。改用這兩個訊號判斷進度：`tasklist //FI "IMAGENAME eq java.exe"` 確認行程還活著，以及輪詢預期產生的截圖檔案是否出現（見下方 SaveShot 用法）。

**log 檔存放位置**：不要寫到 `D:\` 根目錄（沒有 `rm -f` 的 allow rule）。改寫到目前 session 的 scratchpad 目錄，那裡的 `rm -f` 已經有 allow rule。

**每輪跑完、確認截圖沒問題後，記得清掉這次的 `.sikuli`/`.skl`/`.bat`/截圖/log 殘留**（`rm -rf` 會被 permission-lifecycle hook 擋，逐檔 `rm -f` + `rmdir`）。`D:\Dropbox\ImageShare\Dropbox\Game\**` 底下的 `rm -f`/`rmdir` 已經有 allow rule，scratchpad 底下的 `rm -f` 也已開放。不要留在正式工作目錄裡。

### 1b. 本機瀏覽器情境的截圖與操作技巧（2026-07-26 Balalink 案例新增）

如果目標不是遠端遊戲畫面、是本機瀏覽器頁面，不需要建 SikuliX 偵察腳本，直接用 PowerShell 操作更快：

```powershell
Start-Process 'C:\Program Files\Google\Chrome\Application\chrome.exe' '<url>'
Start-Sleep -Seconds 8
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
$b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
$bmp.Save('<輸出路徑>.png')
$g.Dispose(); $bmp.Dispose()
```

這樣開的是**本機真正登入的 Chrome**（跟正式腳本用同一個瀏覽器 profile/cookies），畫面內容才會是真實已登入狀態，不是空白登入頁。這個開新視窗+全螢幕截圖的動作，跟正式腳本平常每天做的事（`ChromeOpen()`）性質相同，屬於例行讀取操作，不需要額外確認。

要操作畫面（點擊/捲動）而不只是看，用 P/Invoke 模擬滑鼠：

```powershell
Add-Type -AssemblyName Microsoft.VisualBasic
[Microsoft.VisualBasic.Interaction]::AppActivate('<視窗標題關鍵字>')   # 先切到目標視窗，不然滑鼠/鍵盤事件會送錯視窗
Add-Type -TypeDefinition '
using System;
using System.Runtime.InteropServices;
public class MouseSim {
  [DllImport("user32.dll")]
  public static extern void mouse_event(uint dwFlags, int dx, int dy, int dwData, int dwExtraInfo);
  [DllImport("user32.dll")]
  public static extern bool SetCursorPos(int X, int Y);
}
'
[MouseSim]::SetCursorPos(<x>,<y>)
[MouseSim]::mouse_event(0x0002,0,0,0,0)   # 左鍵按下
[MouseSim]::mouse_event(0x0004,0,0,0,0)   # 左鍵放開
# 滾輪：dwData 用 int（不是 uint），120 的倍數，正數往上/負數往下
[MouseSim]::mouse_event(0x0800,0,0,-360,0)
```

**注意**：`mouse_event` 的 `dwData`（滾輪 delta）參數宣告成 `int`，不要宣告成 `uint`——負數（往下滾）在 PowerShell 轉型時會直接報錯（`無法將 "-360" 轉換為 "System.UInt32"`），這是實測踩過的坑。`SendKeys`（`{PGDN}` 等鍵盤事件）對某些網站的虛擬捲動容器不一定有效（實測某網站對此完全無反應），滑鼠滾輪模擬更可靠。

### 2. 首頁座標系統

`common.CapturePic()` 或本機截圖存下來的畫面就是**實際螢幕像素**，不是縮放過的預覽圖。這代表截圖裡量出來的座標可以**直接拿去給 `click(Location(x,y))` 用**，不用換算。

### 3. 精確讀座標的技巧：Grid Overlay 裁圖

截圖裡的按鈕通常很小，肉眼在整張截圖上很難點準座標，尤其相鄰兩個元素可能長得像、疊在一起。

做法：用 PowerShell + `System.Drawing` 把截圖的某個小區域裁出來、放大 2-5 倍、疊上格線（10-20px 一條）＋座標數字標籤（標籤數字是**原圖的真實像素座標**，不是裁圖後的相對座標），存成新圖用 `Read` 工具看，這樣就能一眼讀出「這個按鈕中心在原圖的 (x,y)」。放大倍率、格線間距依目標區域大小調整——越小的目標用越高倍率+越密的格線（5-10px）。

```powershell
Add-Type -AssemblyName System.Drawing
$src = [System.Drawing.Image]::FromFile('<截圖路徑>.png')
$rectX = 1150; $rectY = 750; $rectW = 260; $rectH = 200; $scale = 3   # 依實際想看的區域調整
$bmp = New-Object System.Drawing.Bitmap([int]($rectW*$scale), [int]($rectH*$scale))
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
$srcRect = New-Object System.Drawing.Rectangle($rectX, $rectY, $rectW, $rectH)
$dstRect = New-Object System.Drawing.Rectangle(0, 0, [int]($rectW*$scale), [int]($rectH*$scale))
$g.DrawImage($src, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
$pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Lime, 1)
$font = New-Object System.Drawing.Font('Arial', 9)
$brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Yellow)
for ($x = 0; $x -lt $rectW; $x += 20) {
  $g.DrawLine($pen, [int]($x*$scale), 0, [int]($x*$scale), [int]($rectH*$scale))
  $g.DrawString(($rectX+$x).ToString(), $font, $brush, [int]($x*$scale), 0)
}
for ($y = 0; $y -lt $rectH; $y += 20) {
  $g.DrawLine($pen, 0, [int]($y*$scale), [int]($rectW*$scale), [int]($y*$scale))
  $g.DrawString(($rectY+$y).ToString(), $font, $brush, 0, [int]($y*$scale))
}
$bmp.Save('<輸出路徑>.png')
$g.Dispose(); $bmp.Dispose(); $src.Dispose()
```

**要用 PowerShell 工具直接跑，不要包在 Bash 的雙引號字串裡轉呼叫**——`$rect.Width*$scale` 這種運算式在 Bash 轉譯時會被搞爛（實測撞過 `op_Multiply` 找不到的錯誤），必須讓 PowerShell 直接解析。

### 4. 導航技巧：分階段等待 + 探測式截圖

頁面/畫面轉場常常有**過場動畫**（角色立繪淡入、跑馬燈載入條），點下去馬上截圖常常截到動畫還沒播完的中間狀態。

- **不確定要等多久時**：同一輪裡，在點擊後連續截好幾張不同延遲的圖（例如點擊後立刻、+2秒、+6秒），一次跑清楚轉場時間，不用每次都重新relaunch去試。實測某些轉場需要等到 15 秒才穩定，等 2 秒截到的還是載入動畫。
- 每次遊戲全新啟動都要跑完整個登入流程，**耗時數分鐘**，不要為了省事每次探索都全新開一輪；已經確認過的前段步驟可以在同一輪腳本裡串起來，只在還沒把握的最後一步停下來截圖確認，減少 relaunch 次數。**本機瀏覽器情境沒有這個限制**（開瀏覽器只要幾秒），可以更隨意地試錯。

### 6.5 寫回前先用一次性 findAll 驗證腳本確認新樣板圖能用（2026-07-26 Balalink 案例新增）

不用等到整個正式流程跑完（可能要等 15 分鐘甚至隔天排程）才知道新樣板圖有沒有用——把裁好的新樣板圖複製進遊戲的 `.sikuli` 資料夾，寫一支最小的一次性驗證腳本，只做 `find_all` 比對**目前畫面**，不做任何點擊/導航，跑完看 log 裡的比對數量：

```python
try:
    import os, time, sys
    sys.path.append(r"D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\libs")
    import common
    from sikuli import *
except Exception as e:
    import traceback
    print("Import Error: " + str(e)); traceback.print_exc()

BasePath = r"D:\Dropbox\ImageShare\Dropbox\Game"
common.init_paths(BasePath, "<Name>Test", reset_hour=4)
addImagePath(r"D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli")

m1 = common.pic_click("<新樣板圖檔名>.png", method="find_all")
common.savelog(1, "<Name>Test", "matches: " + str(len(m1)))
```

用同一套 `game-sikulix-skl-deploy` 的 `Compress-Archive` → `runsikulix.cmd -r` 方式打包執行，跑完到對應 `Ankulua\0AutoLog\` log 裡看數字。**比對數量 > 0 才動手寫回正式檔案**；如果是 0，代表裁圖還要調整，直接在這個驗證迴圈裡反覆修正，不用猜也不用等正式腳本跑一輪才知道結果（本機瀏覽器情境尤其划算——畫面已經開著，改完裁圖馬上可以重跑驗證，幾秒鐘就有結果）。

**這支驗證腳本本身也是一次性的，跑完要照 §1 的清理規則清乾淨**（`.sikuli`/`.skl`/log），不要留在正式工作目錄裡。


## patterns-and-methods 的方法論 2／7／8 與 Pattern 1／2／觀察（2026-11-22 使用者答「搬到專案記錄（建議）」，自 skill 搬入；原為 agent 自 2026-09 PokeCard 案例整理，非使用者原話）

## 方法論 2：`common.py` `detect_stage()` 的 check-fallback 設計，會讓沒有獨立 check 的 FLOW 步驟同一週期被呼叫兩次（2026-09-14）

### 問題

`plans/pokecard-personalenterlimit-wheeltarget-timeout` Contract QA 計畫審核第一輪抓到：`PersonalEnterLimit()` 的 `WheelToTarget_level` 這個 FLOW 步驟原本沒有定義獨立的 `"check"` 鍵，只有 `"action"`。修法原本只是想幫 `WheelToTarget()` 內部一個零/短等待的 `region.exists()` 加長等待時間——如果直接加長這個函式本身的等待秒數，會同時拖慢兩個完全不同用途的呼叫，其中一個是不該被拖慢的。

### 根因

`libs/common.py` 的 `detect_stage()`：

```python
checker = step.get("check", step["action"])
```

如果 FLOW 步驟沒有定義 `"check"` 鍵，`detect_stage()` 會直接把 `step["action"]` 本身當成「這一步是否已經完成」的探測函式呼叫一次——這是**探測用途**，目的只是想知道「現在進度卡在哪一步」，不是真的要做這一步的工作。如果 `detect_stage()` 判定「還沒到這一步」，`run_flow()` 接著會**再呼叫一次同一個 `action`**做真正執行。**結果是：同一個 FLOW 週期裡，這個沒有獨立 check 的步驟，其 action 函式會被呼叫兩次**——一次是探測（`detect_stage()`），一次是執行（`run_flow()`）。

2026-09-14 真實案例用 log 時間戳直接量測證實：`WheelToTarget()` 內部同一個零/短等待判定，探測呼叫與執行呼叫各自獨立測到 3-4 秒的延遲，兩者量級一致，證實確實被呼叫了兩次。

### 修法設計原則

任何要調整「沒有獨立 check 的 FLOW 步驟」裡某個等待時間/行為的情況，**不能直接改動共用的 action 函式本身**（那樣會同時影響探測跟執行兩種呼叫）。正確做法：

1. **先幫這個步驟補上一個獨立的 `"check"` 鍵**，內容沿用原本（未調整前）的行為，確保探測成本維持不變。
2. **只在 `"action"` 那個 lambda 裡，傳入調整後的新參數**（例如更長的等待秒數、新增的診斷截圖）。
3. 如果調整本身需要新增函式參數（例如本案例的 `click_check_sec`/`stuck_capture_label`），**每個新參數都要重新檢查一次「只出現在 action，還是不小心也出現在 check」**——不能因為已經把第一個參數（等待秒數）處理對了，就假設後續新增的參數（例如診斷截圖開關）自動也會遵守同一個隔離原則；QA 審核時這個案例的第二個新參數（`stuck_capture_label`）第一版設計就沒有明確講清楚該放哪個 lambda，需要額外一輪才補上。

### 已知案例

#### 案例 1：PokeCard `PersonalEnterLimit()` 的 `WheelToTarget_level` 步驟

`plans/pokecard-personalenterlimit-wheeltarget-timeout`，commit `e13f390`。完整推導見該 Contract Evidence F5/F6/F7。

### 適用範圍提醒

這是 `common.py` 這個四支腳本共用函式庫裡的通用機制，不是 PokeCard 專屬——任何腳本只要用到 `run_flow()`/`detect_stage()`，且某個 FLOW 步驟只定義了 `"action"` 沒有定義 `"check"`，都可能撞到同一種「調整action等於連探測一起調整」的陷阱。未來在 Nikke/GF2/GF 遇到類似情況時，先檢查目標步驟有沒有獨立 `"check"`，沒有的話先補上再動手，不要直接改 action 本身。

---
## 方法論 7：使用者給的程式碼範例，先找它在本codebase裡的真實出處，不要只看片段就憑記憶／類比自行加碼（2026-09-21）

### 問題

`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`執行時，使用者給了一段FLOW step範例（`Enter_PVP`），要求把`friend_click()`的換頁部分改成同樣風格。範例本身沒有`backtitle_ok`類的guard，但我認定`friend_click()`原本有這個guard是commit`43b1ad1`修F10事故留下的既有防線，**沒有先去查這段範例在codebase裡是不是真的有出處**，就憑自己對F10事故的記憶推理，自行在合併後的action前面加了一個範例沒有的`backtitle_ok[0] and`前綴，寫進Contract（O3(c)）並讓QA審核通過——QA審核時同樣沒有查出處，只核對了我自己給的推導在邏輯上有沒有內部矛盾，兩者都沒做「這段範例到底是不是編出來的、還是codebase裡已經有一模一樣的東西在跑」這個最基本的查證。使用者事後兩次指出「沒有照要求做」，第二次才回頭查出`Enter_PVP`這段範例**逐字存在**於`PersonalEnterSelfPVP()`（PokeCard.py約686-724行），是真實運作中、用同一套`run_flow()`/`detect_stage()`機制的既有程式碼，其中完全沒有`backtitle_ok`guard——查完之後才發現我加的guard根本是多餘的，防線本來就完整建立在`_process_friend_queue()`自己的guard①上（推導見`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`Evidence O3(c)）。

### 根因

把「這個技術判斷聽起來合理、能自圓其說」當成「這個判斷是對的」——F10事故的guard推理本身沒有邏輯錯誤，錯在**推理的前提沒有核對過**：範例風格是不是本來就已經在同一個codebase、同一套機制下運作過，運作時是否需要這個guard，有現成、可查證的真實案例可以直接核對，不需要自己重新推導一遍「這樣做安不安全」。

### 修法設計原則

1. **使用者提供程式碼片段當範例時，第一步永遠是`grep`它裡面的具體圖片名稱/函式名稱/變數名稱，確認它是不是已經存在於codebase裡**，不要預設這是使用者手打的假想範例。搜尋範圍要包含目標檔案以外的整個repo（這次的`Enter_PVP`就不在`friend_click()`附近，在同一個檔案的另一個函式`PersonalEnterSelfPVP()`裡）。
2. **如果找到真實出處，優先以「這個出處的完整上下文」為準，不要只看使用者貼出來的片段就自行類比**——真實出處往往有更多同構的其他step可以互相對照（這次`PersonalEnterSelfPVP()`裡有3個同構step，不是只有1個，3個一致比1個更能確認「這就是這個FLOW家族的標準寫法」）。
3. **如果找不到真實出處，才輪到自己憑對這個codebase既有機制（guard、timeout、recover設計）的理解去推理安全性**——這時候要在Contract裡明確寫「範例找不到既有出處，以下是自行推導」，讓QA審核者知道這段沒有既有precedent可查證，需要用更高標準檢視。
4. **QA審核計畫時，看到「範例風格」這種措辭，要主動問「這個範例是使用者原創的假想範例，還是codebase裡已經存在的真實程式碼」**，不能只審執行者自己給的推導邏輯通不通——這正是這次QA兩輪審核都沒抓到的缺口。

### 已知案例

- `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`（2026-09-21）：完整過程見上方描述，修正commit `0969bd7`（`game-automation` repo），Contract更正見該Contract Evidence O3(c) 的`contract-amend`。

---

## 方法論 8：「簡化程式碼寫法」跟「減少FLOW的state數量」是兩件不同的事，不能因為要簡化寫法就順便合併state（2026-09-21）

### 問題

`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`裡，使用者要求把`friend_click()`的
`EnterFriendListEntry`+`EnterOthersCollectionPage`兩個FLOW step**的寫法**改成`Enter_PVP`範例那種
terse風格（單一lambda action、鏈式`pic_click`、無中繼函式無多行comment）。我把這句話直接理解成
「把這兩步合併成一步」，一路執行、被使用者糾正method="find"bug（見Pattern 2）、糾正多餘的
`backtitle_ok`guard（見方法論7）**兩輪**之後，仍然維持合併成一步的結構——直到使用者第三次指出
「不是說一個頁面就一個STATE」，才發現前兩輪修正都只是在錯的結構裡修局部細節，核心問題（兩個真實
頁面被硬塞進一個FLOW step）從第一輪執行到第三輪回饋之前，完全沒被觸及。

### 根因

「範例風格」這個詞本身有歧義：可以指「這個FLOW step內部的程式碼寫法」，也可能被誤解成「整個FLOW
應該長怎樣（含state數量）」。使用者給的`Enter_PVP`範例只展示了**一個** step 的寫法，沒有明講「你要
把兩個既有的state合併成這一個」——但因為範例只有一個step，執行時很容易下意識假設「所以我也要產出
一個」，把「風格層級的簡化」跟「結構層級的合併」混為一談，尤其是在已經很想著手簡化、被前一輪的
verbose寫法搞得有點厭煩的心理狀態下，更容易急著合併掉。

### 修法設計原則

1. **收到「把FLOW的某幾步改成範例那種風格」的要求時，先確認範例展示的是「單一step的寫法」還是
   「合併多個state的新結構」**——如果範例只有一個step，預設**只改寫法、不改state數量**，除非使用者
   明確說了「合併」「少一步」「不需要那麼多state」這類字眼。
2. **本專案「一步一個PAGE」是比「程式碼簡潔」更高順位的原則**（`done-friendclick-page-flow.md`
   2026-09-13確立、`pokecard-friendclick-collection-page-split`2026-09-20因為2-step設計的假state
   `check: False`問題被拆回3步而再次確認）——任何簡化工作若結果是「兩個原本各自可偵測的真實頁面，
   合併後只剩一個check」，這本身就是要停下來跟使用者確認的訊號，不是可以事後才發現的細節問題。
3. **改寫FLOW前，先數清楚「簡化前有幾個真實頁面、幾個FLOW step」，簡化後應該維持同樣的頁面數與
   step數**——只有寫法（nested函式→lambda鏈式、多行comment→terse）在變，數量不變。如果簡化過程中
   發現step數量真的需要變動（例如兩個check事實上永遠同時成立，代表根本是同一頁），那是一個獨立、
   需要另外提出並確認的判斷，不能夾帶在「改寫法」這個任務裡順便做掉。
4. **QA審核計畫時，看到「合併成單一FLOW step」這種措辭，要主動核對「這幾個原本的step，check的頁面
   標記是不是同一張圖」**——如果不是同一張圖，代表這是在合併不同的頁面，要求執行者先證明為什麼這個
   合併不違反「一步一個PAGE」，而不是只審合併後的guard/resume邏輯對不對。

### 已知案例

- `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`（2026-09-21）：完整過程見該Contract
  Evidence O3（三個回合的執行歷程），最終修正commit `7be70c9`（`game-automation` repo）。

---
# Pattern（bug pattern）

## Pattern 1：「成功後單次確認閘」（Post-Success Single-Confirmation Gate）

### 症狀（怎麼從 log 判斷是不是這個 pattern）

真實案例的 log 會出現這種矛盾組合：
1. 某個「做實際工作」的函式（例如 `friend_click()`/`daily_get()`）**內部已經記錄成功訊號**（例如 `write_log('xxx done')`，或有對應的 `CapturePic` 截圖存在——**注意 `CapturePic()` 本身不寫 log，只能去 `Ankulua\0AutoLog\Detail\` 資料夾直接找檔案，不能只 grep log 文字**，這是本 pattern 第一個案例踩過的坑）。
2. 但**若干分鐘後**（時間長度精確對應某個 `xxx_TIMEOUT` 常數），這個帳號還是被判定逾時、`STATUS_EXIT`，前面的成功訊號像沒發生過一樣。
3. 關鍵判別特徵：這個「做實際工作」的函式**成功之後**，該帳號在 log 裡完全沒有繼續往下一個狀態的訊號（例如沒有 `Status: daily_get` 這種下一階段的狀態切換訊息），卡在原地直到逾時。

### 根因（程式碼長怎樣）

在 `handle_XXX(account_name, acc)` 這類狀態機 handler 裡，常見寫法：

```python
if XXX(account_name, acc):      # XXX() 做完真正的工作，回傳 True 代表工作已完成
    if BackTitle(acc):           # 緊接著單次呼叫 BackTitle() 確認「有沒有真的回到標題」
        acc["status_time"] = time.time()   # 只有這個巢狀 if 裡面才會重設計時器
        acc["status"] = NEXT_STATUS         # 也只有這裡才會推進狀態
```

`BackTitle()` 是**單次嘗試**（不是 while 迴圈跑到真的成功才返回，見 `BackTitle()` 自己的設計），如果 `XXX()` 真的成功了，但緊接著這一次 `BackTitle()` 剛好沒在它自己的重驗證視窗內確認回到標題——**外層 `if BackTitle(acc):` 就是 False**，`status_time` 不會重設、狀態不會推進，`XXX()` 剛剛做完的實際工作（可能耗時數分鐘到十分鐘）**成果被整個丟棄**。

**最壞的情況**（讓這個 pattern 從「效率損失」升級成「永久卡死」）：如果 `XXX()` 本身是「佇列驅動」設計（drain 一個佇列，佇列空了之後，`XXX()` 結構上就**不可能**再回傳 `True`），那麼「這次成功」是**唯一一次**能推進到下一個狀態的機會。單純只是「延後計時器重設時機」（例如改成 `XXX()` 一成功就先重設 `status_time`，不等 `BackTitle()` 結果）**沒有用**——因為外層的 `if XXX(...):` 之後永遠不會再進得去，只是把「注定發生的逾時」延後一個完整的 timeout 週期再發生一次，帳號依然永遠推進不到下一個狀態。必須**在這唯一一次機會內**想辦法提高確認成功的機率，而不是延後失敗發生的時間點。

### 診斷方法

1. 找到疑似卡住的帳號、疑似的 `handle_XXX()` 函式。
2. 檢查 `Ankulua\0AutoLog\Detail\` 資料夾（不是只 grep log 文字！）有沒有 `XXX()` 對應的成功截圖（`FCDone`/`DGDone`/`DRClaim`/`MRDone` 這類命名）存在，且時間點落在逾時判定之前。
3. 若截圖存在但帳號依然逾時退出：
   a. 檢查 `handle_XXX()` 的程式碼，是不是「`if XXX(): if BackTitle(acc): 推進`」這種巢狀結構。
   b. 用 log 時間戳精算：從 `XXX()` 內部成功訊號的時間點，到帳號被判定逾時的時間點，是否剛好等於某個 `xxx_TIMEOUT` 常數（±一個 tick 的誤差）——這是判斷「確實是舊 status_time 沒被重設、被舊時鐘打到」的關鍵佐證，不能只憑巧合猜測。
4. 檢查 `XXX()` 本身是不是「佇列驅動、佇列清空後結構上不可能再回傳 True」的設計（讀 `XXX()` 內部迴圈邏輯，看失敗分支是不是無條件 `return False`，沒有「佇列非空但這次沒處理完，可以下次繼續」這種部分進度保留機制）。這一步決定了修法方向（見下方）。

### 修法設計原則

- **如果 `XXX()` 是佇列驅動、一次性設計**（例如 `friend_click()`）：修法是把 `if BackTitle(acc):` 改成**有界重試**（有界次數、每次間隔數秒），在**同一次** `handle_XXX()` 呼叫、還沒 return 給外層之前完成，直接提高「這唯一一次機會」確認成功的機率。**不要**只是提前重設計時器——那無法解決「之後永遠進不去這個 if 區塊」的根本問題。
- **如果 `XXX()` 本身有「用旗標快取已完成」的設計**（例如 `daily_reward()` 用 `acc["daily_reward_claimed"]` 這種欄位、且對應的完成判斷是**真實遊戲畫面持久狀態**而不是一次性動作）：這種情況下 `XXX()` 在後續呼叫可能可以**便宜地**再次回傳 `True`（不用重做整個耗時的實際工作，只要重新確認畫面狀態），此時單次 `BackTitle()` 確認雖然同樣有風險，但下一次外層 tick 呼叫 `handle_XXX()` 時，`XXX()` 可能可以快速再次成功、再給 `BackTitle()` 一次機會——嚴重度比佇列驅動的情況低，但**不是完全沒有風險**，仍建議評估是否也要加有界重試，特別是如果外層呼叫的間隔很長（例如卡在別的帳號的長時間呼叫後面排隊）。
- 有界重試前務必確認：
  1. 重試的總耗時上限，不會被外層的逾時檢查機制中途打斷（要先確認逾時檢查是「只在下一次呼叫開頭執行一次」還是「執行期間會被中斷」——本專案第一個案例確認 PokeCard.py 的設計是前者，重試在同一次呼叫內是安全的，但這個假設**不能無條件套用到其他腳本**，Nikke/GF2 的主迴圈設計要另外核對）。
  2. 重試的總耗時不會撞到更上層的其他 escalation/timeout 門檻（例如 `BackTitle()` 自己內部可能有更高層級的重開機 escalation timer，要算清楚安全邊界）。
  3. 有界重試只能增加「確認成功」的**機會次數**，不能放寬「必須真的確認成功才推進」這個判斷標準本身——重試全部失敗，還是要維持原本「不推進」的安全行為，交由外層既有的逾時機制兜底退出，這樣才不會引入新的「沒真的完成也推進」的風險。

### 已知案例

#### 案例 1（已修復，確認案例）：PokeCard `handle_friend_click()`

- **腳本／函式**：`PokeCard.py` 的 `handle_friend_click()`（約1146-1184行，2026-09-13修復後行號）
- **佇列驅動性質**：`friend_click()` 內部的 40 次拖拉迴圈，佇列清空後任何重新呼叫在第一次迭代 `dragged_count` 必為 0、結構上只會 `return False`，不可能再 `True`——確認是「唯一一次機會」型。
- **真實案例**：2026-09-13 15:30:29，account1 的 `friend_click()` 真的完整跑完（`Detail/153029_account1FCDone.png` 為證），緊接著的單次 `BackTitle(acc)` 疑似沒在 10 秒視窗內確認回到標題，`status_time` 未重設，帳號在下一輪 tick（15:30:52）被舊計時器立即判定 `FRIEND_CLICK_TIMEOUT`（13分鐘）逾時退出——即使佇列早已清空。
- **修復**：`BackTitle(acc)` 改成有界重試。commit `0fb9a1be9241eea0d90e8f884a3620ec5eee795b`（`game-automation` repo）。
- **驗證**：2026-09-13 19:12:22~19:23:04真實案例，account1 的 `friend_click()` 成功後約32秒內狀態正確推進到 `daily_get`——修復生效，這是同一天稍晚的真實情境確認。
- **完整推導過程**：`../pokecard/plans/pokecard-friendclick-completion-timing/pokecard-friendclick-completion-timing.md`（Contract，含完整Evidence）、`../pokecard/runtime/PROCESS_LOG.md`「2026-09-13（續）」節。

#### 案例 2（已確認，第二個確認案例）：PokeCard `handle_daily_get()`

- **狀態更新（2026-09-13 稍晚，同一天）**：原本記錄為「懷疑，尚未驗證」，已用更精確的 log 時序核對排除「單純排程沒排到」的替代解釋，**確認是同一個 Pattern 1**，且額外發現一個複合、獨立的放大因素（見下方）。
- **精確時序**（`PokeCard_2026-09-13_Log.txt` + Detail log 交叉核對，非引用摘要）：account1 的 `daily_get()`（`plans/pokecard-daily-chain-state-refactor` 已改寫的 FLOW 設計）在 19:23:04 這次 tick 內部開始執行，19:25:04 這次 tick 內完成 FLOW，19:25:25 記錄 `daily_get done`。`handle_daily_get()`（`PokeCard.py:1201-1205`）`if daily_get(...): if BackTitle(acc): 推進` 這個巢狀結構裡，`daily_get()` 內部 `_claim_free_gift()` 第851行**已經**呼叫過一次 `BackTitle(acc)`（捨棄回傳值），`handle_daily_get()` 自己緊接著的**第二次** `BackTitle(acc)` 呼叫才是真正決定要不要推進狀態的那次——這次呼叫在極短窗口內（19:25:25-19:25:37之間）失敗，`status_time`（19:23:04 設定）沒有被重設。account1 最終在 19:35:56 被判定逾時，此時距 19:23:04 已過 772 秒，**遠超** 600 秒 `SECONDARY_TIMEOUT`（不是壓線，差距 172 秒，排除純粹計時誤差的可能性）。
- **排除「單純排程沒排到」的替代解釋**：確實排除了——但不是因為 account1 有被持續 tick 到，而是反過來確認了**排程沒排到本身也真實發生、且是一個獨立的複合因素**：account2 從 19:25:37 開始自己的 `friend_click()` 40-loop，持續佔用單執行緒主迴圈直到約 19:35:44-50，這段期間 account1 完全沒有被 tick（Detail log 兩帳號的 log 行在這段時間完全互斥缺席）。這證實了 `plans/pokecard-friendclick-queue-drain-timeout` Contract 當初 F4/F5 明確稽核過、但**刻意排除在該次修復範圍外**的風險（見該 Contract Evidence F5：「這裡只給 friend_click 這一個 handler 多留 3 分鐘餘裕，不動全域 SECONDARY_TIMEOUT，daily_get/daily_reward/mail_receive 三個 handler 維持原本 10 分鐘不變，不在本次稽核範圍內」）——今天是這個被 deferred 的風險第一次有真實案例證實會實際發生。
- **根因判定**：兩個獨立問題疊加，缺一都不會今天這樣確定逾時：(1) Pattern 1 確認閘 bug 是**必要**根因——第二次 `BackTitle(acc)` 若當下成功，status_time 會在 19:25:2x 左右重設，account1 會直接推進，完全不需要依賴後續任何一次 tick；(2) 跨帳號飢餓是**放大**因素——`daily_get()` 本身是 FLOW 設計（非佇列耗盡型 one-shot，check 條件基於遊戲畫面持久狀態「已兌換」），理論上能在後續 tick 便宜地再次回傳 True、再給 BackTitle 一次機會，但飢餓長達 10 分鐘+，這個「便宜重試」安全網完全沒機會發揮作用。
- **與案例1（friend_click）的關鍵差異**：friend_click 是一次性佇列耗盡設計，錯過單次確認機會是**永久性**（結構上不可能再 True）；daily_get 有便宜重試安全網，錯過單次確認機會理論上**可能**靠下一次 tick 自我修復——但這次因為跨帳號飢餓的窗口（10分鐘+）比 daily_get 自己的 SECONDARY_TIMEOUT 預算還長，安全網沒機會生效。這代表「有便宜重試設計」不能單獨當作免疫 Pattern 1 的理由，還要看「下一次 tick 保證多快會來」這個排程層面的假設是否成立。
- **修復已實作（O1+O2 GREEN，QA計畫審核兩輪核准）**：`handle_daily_get()` 的第二次 `BackTitle(acc)` 確認改成有界重試——同一個 fix pattern 的第二次應用，直接在單次呼叫內最大化確認成功機率，不依賴等待下一次 tick。耗時安全邊界：`daily_get()` 到這一步已耗用約154秒，600秒預算還剩約446秒，3次重試最壞情況約63秒，遠低於剩餘預算，也不會撞到 `BackTitle()` 900秒 escalation 門檻。commit `2253264`（`game-automation` repo）。**851行 `_claim_free_gift()` 內部另一次獨立的 `BackTitle(acc)` 呼叫維持不動（O1 item6，disposition=accept）**：851到1203之間 `daily_get()` 還有一次無條件完成確認檢查（870行），畫面狀態可能已變化，重用851的舊回傳值反而不如1203重新確認準確。跨帳號飢餓的 SECONDARY_TIMEOUT 預算問題維持原本 deferred 狀態，另外追蹤（見下方觀察章節）。O3（真實情境驗證）尚未發生，維持RED。
- **完整推導過程**：`../pokecard/runtime/PROCESS_LOG.md`「2026-09-13（三續）」節；完整O1六項稽核＋O2修復細節見 `plans/pokecard-dailyget-completion-timing/pokecard-dailyget-completion-timing.md` Evidence 段落。
- **✅ O3真實情境驗證GREEN（2026-09-14 08:33-09:11）**：修復commit `2253264`後第一次真正被載入執行的process，account1/account2均完整跑完friend_click→daily_get→daily_reward→mail_receive→exit全程，無任何timeout，`RunSelfPVP COMPLETE`無「secondary phase timed out」，`daily_reward`成功上鎖。**這是本pattern案例2的完整閉環確認**——同一個fix pattern（有界重試）現在有2個獨立案例都經過「真實案例發現→根因判定→修復→QA審核→真實情境驗證成功」的完整週期，SKILL化的收錄門檻已經達到有意義的程度。
- **補充（2026-09-13 21:58狀態檢查）：同一天第3次真實案例，pre-fix，時序特徵幾乎一致**：修復commit `2253264`（21:01:50）之後，發現目前仍在執行中的PokeCard process啟動於20:54:08（早於fix，跑的是修復前舊碼），這個process裡account1的daily_get在21:20:33又逾時一次——account1 friend_click 21:03:18→daily_get最後一次tick 21:09:32→沉默→21:20:33逾時，同時段account2的friend_click() 40-loop（狀態進入時間戳21:09:57，非先前記錄的21:10:10——`plans/pokecard-secondarytimeout-cross-account-margin` Contract QA審核時重新核對log發現此處四捨五入/轉述誤差並更正）到21:20:10，共613秒，完整覆蓋沉默窗口。這是**同一根因的第3次真實確認**（不是新案例，跟案例2是同一個bug同一組account/handler），因為是pre-fix，不能當作O3的反例，但進一步鞏固「confirmation閘失敗+跨帳號飢餓」複合機制判斷的信心。**O3的真實驗證，需要等這個process真正重啟後才會發生**——目前沒有證據顯示即將重啟，持續被動觀察。

---

## Pattern 2：把「單一click後被動驗證」的FLOW範例風格，誤套進「多個不同click」的情境，`method="find"`悄悄吃掉真正該點的那一下（2026-09-21）

### 症狀（怎麼從 log 判斷是不是這個 pattern）

某個FLOW step的action剛被簡化成`click1 and click2(method="find")`這種鏈式寫法後，同一個帳號開始無限重演同一個循環：進某個中繼畫面 → 呼叫`BackTitle()`回title → 重新導覽 → 又卡在同一步。log裡會看到`[pic_click][find] Found: xxx.png`（不是`[exist]`或`[wait]`），緊接著同一個FLOW的下一步立刻`fail`，然後`BackTitle()`相關的一串`Not Found`檢查。

### 根因（程式碼長怎樣）

`common.py`的`pic_click()`，`method="find"`的語意是**「尋找不點擊」**——只確認畫面上有沒有這張圖，不會真的觸發點擊。這個method存在的原意是：**同一張圖**先被某個`check`或前一個click當「目的地標記」用，這裡只是在action的最後**再次被動核對一次「有沒有真的到達」**，不需要也不應該再點一次。

如果把這個寫法套用到「兩個不同的click各自代表不同導覽動作」的情境（例如「點A圖進入頁面X，再點B圖進入頁面Y」），在第二個click上用`method="find"`，程式碼看起來完全正常（不會報錯、log會顯示`Found`），但**B圖對應的那次真實點擊永遠不會發生**——畫面停在頁面X，永遠到不了頁面Y，任何依賴「已經在頁面Y」的後續判準（例如下一個FLOW step的`check`／`guard`）就會永遠失敗，觸發現有的recover機制（`BackTitle()`），形成看起來像「導覽失敗」但其實是「根本沒點」的無限迴圈。

### 判別關鍵：怎麼分辨這個action該不該用`method="find"`

- **`action`裡某個click的目標圖，跟這個FLOW step自己的`check`用的是同一張圖** → 這個click是「點完之後被動驗證有沒有到」，適合`method="find"`（或乾脆省略，因為`check`本身下一輪就會再驗證一次）。
- **`action`裡兩個（或更多）click的目標圖彼此不同、各自代表不同的導覽動作** → **全部都要用真的會點擊的method**（預設`method="exist"`或`method="wait"`），最後如果還想加一道「確認真的到達」的驗證，要**另外多加一個clause**、目標圖用`check`同一張，不能把某個「還沒點過的導覽click」偷懶接上`method="find"`頂替。

### 已知案例

- **PokeCard `friend_click()`換頁FLOW簡化（`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`，2026-09-21）**：把原本兩步（各自點擊`1780562075422.png`進好友清單、`1780562096236.png`進收藏頁）簡化成單一FLOW step時，直接照抄使用者提供的範例風格（`click1 and click2(method="find")`）——但範例裡`click2`跟該step自己的`check`本來就是同一張圖（單一click+被動驗證），這裡卻把`click2`寫成一張**跟check不同**的圖（`1780562096236.png`，收藏頁分頁鈕，check用的是`1780562135525.png`，收藏頁到達標記）。結果：進好友清單頁後，只「確認」收藏頁分頁鈕存在、從未真的點下去，帳號卡在好友清單頁，`_process_friend_queue()`的頁面確認guard每次都找不到收藏頁標記、每次都觸發`BackTitle()`，形成新的無限迴圈（使用者回報「flow沒有照要求做，又loop了」才發現）。修法：把第二個click改回真的會點擊的method，並且**額外**加第三個clause（`common.pic_click(check同一張圖, method="find")`）當被動驗證，才是範例風格的正確套用方式。commit `556c790`（`game-automation` repo）。**這個修法本身修對了method="find"的用法，但當時仍維持「兩步合併成一步」的結構——這個結構後來被方法論8指出的更根本問題（簡化寫法不等於減少state數量）推翻，最終改回3-step（commit `7be70c9`）。這裡的`click1 and click2(method="find")`結尾範例僅供理解method="find"語意，不代表最終shipped的FLOW結構，完整最終版見方法論8。**



## 2026-11-22 /game-log-review 指令移出的案例與句子（原文未改）

依使用者裁示「照建議做」（git/commit 邊界句、「一次最多 4 題」刪除；2026-10 案例搬到專案記錄）。

[原第19行，已刪] 2. 在 workflow-backup 跑 `git fetch --all` ＋ `git status -sb` 確認跟 `origin/main` 的落後情況（`git pull --ff-only` 在這台機器曾報 `Cannot fast-forward to multiple branches`，2026-10-02），並看 `STATE.md`／`runtime/PROCESS_LOG.md` 最新日期，避免跟其他 session（GF2/PokeCard 等session常做同款routine log review）重複記錄同一天。

[一次最多4題] ；一次最多 4 題，超過的依嚴重度排序先問前 4 題，其餘留在 item 的 `待裁示`）

[邊界句，已刪] - `workflow-backup` 文件異動完成後不自動 commit，等使用者確認，除非使用者觸發本 command 時已一併指示 commit

[案例搬出] 2026-10-04 案例：10-03 有一輪 run 沒有 `Nikke_End`（Start 2／End 1），只靠 `game-log-query` 完全看不到。

[案例搬出] （例如 2026-10-05 F2 `NameError`）

[案例搬出] （主 log 的 `EnterGame RebootRemote` 與截圖 `…RebootRemoteByC.png` 都要掃，2026-10-06 第一次只掃 `RebootRemoteByChrome` 漏掉）

[案例搬出] 2026-10-01 真實案例：Nikke 連續28小時零log，根因是排程器被手動暫停，不是沒有異常——沒查 scheduler log 會誤判。

[案例搬出] （2026-10-02 Nikke 案例：9 筆裡只有 1 筆是真正的 timeout 觸發，6 筆是迴圈唯一的正常出口）

[案例搬出] 2026-10-06 案例：只看 log 以為是樣板圖問題，打開截圖才發現 10-05 run#1 遊戲 PC 畫面被 Windows「遠端桌面連線」錯誤對話框蓋住 2 小時以上、F17 出現第二種畫面（作者個人頁）。取樣要跨時間點（頭／中／尾），並依時間回對照到主 log 的函式。注意：`GirlsFrontline*.png` 是 GF2 的模擬器畫面，不是遊戲 PC 的 CRD 畫面，不能用來推論 Nikke 當時的畫面；`method="exist"` 的探測失敗沒有截圖，沒有截圖就只能寫「沒有畫面證據」


## 2026-11-22 第 6 輪 simply-check 移出的內容（原文未改）

來源：sop-template-recapture §6.1案例B／§6.2／§6.4 腳本／§7 XxxEndDate／原18行、fix-flow-details L29 原句、patterns-and-methods 方法論 3/4/5 擴寫與 PokeCard 案例、game-log-review 原句。

#### 6.2 「存在確認用」的變數沒有直接對應時怎麼辦

如果新版畫面沒有舊版那種明確的對應元素，找**任何穩定存在、點擊後無副作用**的元素代替，只要：
1. 它在到達目標畫面後**必定**可見（`exists()` 檢查才會準）
2. 點到它**不會**觸發不想要的副作用

不需要湊出「語意上完全對應」的元素，重點是「存在=已到達目標畫面」這個訊號要可靠，點擊安全。


---

#### 6.4 裁圖與命名的具體做法

裁圖存檔位置固定是對應遊戲的 `.sikuli` 資料夾，檔名沿用這個 repo 一貫的風格（毫秒時間戳數字，例如 `1783007452070.png`，可用 `[DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()` 產生）：

```powershell
Add-Type -AssemblyName System.Drawing
$destDir = 'D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli\'

function Crop-Save($srcPath, $x, $y, $w, $h, $outName) {
    $src = [System.Drawing.Image]::FromFile($srcPath)
    $rect = New-Object System.Drawing.Rectangle($x, $y, $w, $h)
    $bmp = New-Object System.Drawing.Bitmap($w, $h)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.DrawImage($src, (New-Object System.Drawing.Rectangle(0,0,$w,$h)), $rect, [System.Drawing.GraphicsUnit]::Pixel)
    $bmp.Save((Join-Path $destDir $outName))
    $g.Dispose(); $bmp.Dispose(); $src.Dispose()
}

$base = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
Crop-Save '<截圖路徑>' <x> <y> <w> <h> "$($base).png"
```

裁完用 `Read` 工具**逐一檢查每張裁圖**，確認：(a) 內容是目標文字/圖案本體、可辨識；(b) 沒有超出目標範圍帶到鄰居的內容（見 §6.3）。有問題就用同一個檔名重裁覆蓋（不要留一堆版本），改小/改移座標後再檢查一次。


---

**案例 B（非限時活動情境，NIKKE `Balalink()`，2026-07-26）**：`BalalinkPostClick()` 用 `find_all` 同時比對兩張樣板圖找貼文列表項目——`1778036599062.png` 是「+追蹤」小型白底文字按鈕（未追蹤狀態）、`1778036671190.png` 是「person+加號」小圖示（未追蹤狀態的圖示變體）。blablalink.com 在 2026-07-23 前後改版，新設計把「+追蹤」換成大型藍底按鈕、另外新增了「已追蹤」的獨立圖示（person+checkmark）。用 grid overlay 讀出新按鈕在畫面上的精確邊界（`x:1198-1288, y:522-556`），裁出新版「+追蹤」按鈕與「已追蹤」圖示兩張樣板圖，語意對應維持不變（一張代表未追蹤可點擊項目、一張代表已追蹤項目），只是視覺樣式整個換掉。

---

2. 如果確認是彈窗、且你目前持有 `RemoteRun_lock.txt` 的 semaphore 鎖（代表沒有其他腳本正在操作同一畫面），可以直接用 §1b 的 P/Invoke 滑鼠模擬手動點掉彈窗的關閉按鈕（通常是右上角 X），讓偵察腳本自己接手繼續往下跑，不需要重新設計程式邏輯去處理這個彈窗。

---

裁完圖，對照回正式檔案裡引用樣板圖的變數/字串，把新裁出來的圖檔名換上去（保留原本的 `Pattern(...).targetOffset(...)`/`similar(...)` 包裝與否，依裁圖是否已經自帶精準範圍決定）。如果是限時活動情境，同時更新對應的 `XxxEndDate` 成新活動的實際結束日期。

---

有的話請它關閉，或以正常關視窗方式關掉（不強殺、不丟棄未存檔）。

---

[36-75]
### 問題

回顧 2026-09-11～09-15 這段期間 PokeCard.py 累積的一系列 Contract 修復，有明顯的「遇到間歇性失敗 → 延長某個等待/timeout 常數」傾向：

| 常數/參數 | 走向 | Contract |
|---|---|---|
| `SECONDARY_TIMEOUT` | 600秒→780秒→840秒（兩次調高） | `pokecard-secondarytimeout-cross-account-margin`、`pokecard-friendclick-cross-account-starvation-root-fix` |
| `FRIEND_CLICK_TIMEOUT` | 新增專屬780秒（原共用600秒） | `pokecard-friendclick-queue-drain-timeout` |
| `WheelToTarget()` 的 `click_check_sec` | 新增可選參數，`PersonalEnterLimit()`呼叫點傳30秒 | `pokecard-personalenterlimit-wheeltarget-timeout` |
| `Enter_battle()` 的 `sec` | 新增可選參數，`PersonalEnterLimit()`呼叫點傳15秒 | `pokecard-personalenterlimit-enterbattle-zerowait` |
| `BackTitle()` 有界重試 | 單次呼叫改有界重試（不是延長單次等待，但同樣是「多給機會」而非「讓判斷本身更準」） | `pokecard-friendclick-completion-timing`、`pokecard-dailyget-completion-timing` |

這個模式本身**不是錯的**——每一項都有真實案例佐證、都通過QA審核、都解決了當時觀察到的具體逾時/卡死症狀。但使用者指出一個更高層次的問題：**這一連串修法的共同效果是「讓程式不會意外死掉」，不是「讓圖片辨識/點擊本身更準」**。系統可以持續維持「偶爾失敗、但靠更寬的容錯預算撐過去」的狀態，永遠不會真正變快、變順——因為根本沒有動到失敗率本身。

### 根因

`pic_click()`/`region.exists()` 這類圖片比對呼叫失敗時，可能的根因至少有兩種完全不同的類型，但過去的修法習慣性只往其中一種方向想：

1. **時機類（timing）**：畫面確實需要更多時間才會渲染完成、動畫還沒播完、轉場延遲——這種情況下，同一張圖片本身沒有問題，只是檢查得太早。**延長等待秒數是正確且對症的修法**。
2. **精準度類（precision）**：樣板圖裁切範圍不夠準（帶到鄰居元素、裁到格子外）、`similar()` 閾值設定不合適（太嚴格找不到、太寬鬆點錯）、`targetOffset()` 座標偏移不對、或遊戲畫面改版後樣板圖本身已經過期。**這種情況下，無論等多久都不會變成功**——因為問題不是「還沒到」，是「永遠對不上」。延長等待對這類根因**完全無效**，只是把「多久之後才判定失敗」往後拖，掩蓋了真正的問題，讓系統看起來「暫時沒事」但實際點擊準確率沒有任何改善。

過去的修法在**判斷根因類型**這一步做得不夠嚴謹：多數 Contract 的O1稽核**先驗證了「延長等待有沒有幫助」（時機類假說），但沒有同等力度地去核對「樣板圖本身是否精準」（精準度類假說）**——樣板圖重抓的失效模式「症狀完全一樣，但處理方式截然不同」，且要求先排除timeout太短再進樣板圖重抓SOP；但實務上，一旦「延長等待」這條路徑的間接證據（例如同一張圖之前有成功過）看起來說得通，就傾向直接採用，沒有同等認真地去看樣板圖本身、去實際核對畫面。

### 修法設計原則（2026-09-17起，未來所有PokeCard/Nikke/GF2圖片點擊相關Contract適用）

1. **遇到`pic_click`/`region.exists`間歇性失敗，預設先假設是精準度問題，不是時機問題**——這跟過去的預設順序相反。O1稽核必須把「樣板圖裁切/閾值/座標是否精準」列為**優先**核對項目，不能只把它當作「延長等待假說」的陪襯競爭假說。
2. **只有在有直接證據（畫面截圖比對）確認樣板圖本身沒問題、失敗純粹是渲染延遲時，才採用延長等待這條路**——`pokecard-personalenterlimit-enterbattle-zerowait`的`Enter_battle`案例是這個標準的正確示範：用「同一張圖在同一個session裡有18次成功案例」這個直接證據，明確排除了樣板圖過期假說，才判定延長等待是對症的。**沒有這種強度的證據支持時，不能只因為「加長時間看起來有效」就採用，必須先走`game-sikulix-template-recapture`SOP做實際畫面核對**。
3. **看到「同一張圖有時成功、有時失敗」這個現象時，不要只滿足於『所以樣板圖是有效的、問題在等待時間』這個結論**——要進一步追問：**為什麼同一張圖的辨識穩定度不夠高**？是不是相似度閾值(`similar()`)卡在邊界值、裁切範圍留了太多可能因畫面雜訊/動畫幀差異而變動的區域、或目標元素本身在畫面上的位置/大小有正常的微幅浮動？**這些都是可以透過重新裁圖、調整閾值來直接提升精準度、進而縮短平均等待時間、減少重試次數的真實優化空間**——不是只能在「等更久」或「維持現狀」兩者之間選。
4. **「加timeout」跟「確認閘有界重試」是兩種不同性質的修法，不要混為一談**——確認閘的有界重試（Pattern 1，已搬到 game-fix 專案 `runtime/PROCESS_LOG.md`）解決的是「單次確認嘗試運氣不好」，重試次數本身不代表對圖片精準度做了任何事；如果重試3次都失敗的比例仍然偏高，那才是精準度問題的訊號，不能無限增加重試次數/延長timeout來「解決」，那只是把同一個逃避精準度問題的做法換一種形式重演。
5. **既有已經調高的timeout/新增的重試機制不需要現在就回頭撤銷**——這些都是有真實案例佐證、通過QA審核的既有修復，繼續生效；但**未來新的Contract不應該再把「調高某個常數/新增等待參數」當作第一直覺的修法方向**，要先走完精準度排查（比對現行樣板圖與真實畫面、核對裁切/閾值/座標）並記錄排除結果，才能考慮時機類修法。

### 適用範圍提醒

這不是PokeCard專屬——Nikke/GF2 只要遇到`pic_click`/`region.exists`間歇性失敗症狀，都要先走這套判斷順序（精準度優先、時機類需要直接證據支持）。這條方法論的判斷準則是「什麼時候該重抓圖、什麼時候可以合理改採時機類修法」。

### 已知案例

- **正確示範**：`pokecard-personalenterlimit-enterbattle-zerowait`（2026-09-15，commit`53290f0`）——O1稽核用「同圖18次成功案例」的直接證據明確排除樣板圖過期假說後，才採用延長等待，且同時核對了另一個非時機類的競爭假說（畫面被彈窗遮蔽），沒有只往時機類單一方向想。
- **待重新檢視、本方法論建立前的既有修復**（不代表這些修法錯誤，只是判斷過程沒有同等力度核對精準度類假說，記錄供未來若同一症狀復發時參考）：`pokecard-secondarytimeout-cross-account-margin`、`pokecard-friendclick-queue-drain-timeout`、`pokecard-personalenterlimit-wheeltarget-timeout`——這三份的O1稽核重心都在「量測實際耗時、調整timeout/等待秒數的數值」，沒有花對等篇幅去核對對應樣板圖本身的裁切/閾值/座標精準度。


---

[106-108]
**（2026-09-17 post-execution 更正）原始範例（含使用者提供的原文）漏了 `region=region`**——`pic_click()` 的 `region` 參數預設 `None`、內部 `reg = SCREEN if region is None else region`，漏寫這個參數會讓檢查對象從「這個帳號自己的 516×965 子畫面」變成「整個螢幕」。PokeCard 兩帳號視窗同時在螢幕上時，這會讓 account1 的檢查誤命中 account2 視窗裡的同一顆按鈕（反之亦然），回傳 truthy 讓 FLOW 誤判已推進、且因為誤命中不會走 Not Found 分支，`CapturePic` 也不會觸發——恰好摧毀這整條方法論想要的「失敗才留證據」效果。**换成 `method="find"`/`"wait"` 時，只要原本的 `region.exists()` 有帶 `region=` 參數，新寫法必須原樣保留，不能因為換了呼叫方式就順手漏掉。**上面範例已更正，PokeCard 實際程式碼（`Enter_battle()`/`PersonalEnterSelfPVP()`共5處）已於`plans/pokecard-timeout-inflation-revert`commit`572f0c9`同步修正。

（已套用到現行 `PokeCard.py` 的 `Enter_PVP` 步驟，約 711-716 行；本次僅改這一處，其餘既有的裸 `region.exists()` 呼叫未動，見下方「適用範圍」。）

---

[112-119]
### 發現：`common.pic_click()` 的 `method="find"`／`method="wait"` 現在都內建失敗自動截圖

核對現行 `Sikulix-new\libs\common.py`：

- `method="find"`（340-358 行）：`m = reg.exists(target, sec)`，**找不到時**（346-353 行）呼叫 `CapturePic("{}_{}".format(time.strftime('%H%M%S'), pic))` 存一張全螢幕截圖到 `Detail\` 資料夾，然後才 `return m`（`None`）。
- `method="wait"`（383-402 行）：`reg.wait(target, sec)` 拋 `FindFailed` 時同樣呼叫 `CapturePic(...)` 再 `return None`。
- 兩者回傳值語意跟裸 `region.exists(img, sec)` 完全相同（有找到回傳 match 物件、沒找到回傳 `None`／拋例外後回傳 `None`），可以直接放進 `and` 鏈或包 `bool()`，**不需要改動任何判斷邏輯**，純粹多換一層呼叫就白拿失敗自動截圖這個診斷能力。
- `CapturePic(item)`（199-211 行）：`item` 會被截斷到前 22 個字元再補 `.png`——樣板圖檔名本身較長時，存檔檔名可能跟原始樣板圖檔名對不太上（開頭幾個字通常還看得出來，只是被截斷），不影響功能，只是記住這個限制，不要拿存檔檔名反推正確的原始樣板圖檔名。

---

[125-130]
判斷「預期會不會出現」的具體依據：

1. **這個檢查點依照設計，正常流程走到這裡就應該要找到**（例如上面範例：點了「與他人對戰」進場按鈕之後，理論上會轉場到私人房間頁面，`pvp_private_pvp_btn.png` 找不到代表轉場失敗或卡住，是真正的異常）——這種用 `method="find"`，找不到本身就是值得留證據的事件。
2. **這個檢查點只是「順便看一下現在是不是已經在某個狀態」的探測，找不到是流程的正常一部分，不代表異常**（例如 FLOW 步驟自己的 `"check"` lambda 常見的 `region.exists(img, 0)` 零等待探測——沒到那個階段本來就會找不到，這是每個週期都會發生的常態，不是卡住）——這種維持裸 `region.exists()`，不要換成 `method="find"`，否則每個正常探測週期都會截一張圖，累積大量雜訊，稀釋掉真正異常時的截圖訊號。

簡化判準：**這次「找不到」如果本身就是一個值得記錄的異常訊號，換 `method="find"`；如果「找不到」是預期內、常態性的探測結果，維持 `region.exists()`。**

---

[132-146]
### 修法設計原則

1. 新寫的 FLOW `check`/`action` lambda，只是要「確認某張圖存在、不需要點擊」，且屬於上述準則第 1 類（預期會出現）時，優先寫成 `common.pic_click(img, sec=N, method="find")`，不要寫裸 `region.exists(img, N)`。
2. 需要「等到出現才點擊」的情境，本來就該用 `method="wait"`（已經有自動截圖），這條方法論只是把「純確認、不點擊」的情境也納入同一套習慣。
3. **既有程式碼裡已經手動加了客製化截圖參數的地方**（例如 `WheelToTarget()` 的 `stuck_capture_label`、`Enter_battle()` 的同款設計，見上面方法論 3 相關 Contract）**不需要現在回頭砍掉重寫**——這是修復當下 `pic_click()` 還沒有內建自動截圖時的產物，兩種機制目前並存；但新寫的程式碼優先直接用 `method="find"`/`"wait"`，不用再手動設計一次性的截圖參數。
4. 這條方法論不要求現在就回頭把全部既有的裸 `region.exists()` 呼叫都改掉——照方法論 3 的既有慣例，只在「摸到哪一段程式碼」或「新開的 Contract 剛好涉及這個檢查點」時，依上面的判斷準則決定要不要順手換掉，不是一次性全面重構。
5. **轉換時原本的 `region=` 參數必須原樣保留**（2026-09-17 新增，來自一次真實回歸）：`region.exists(img, N)` 換成 `common.pic_click(img, sec=N, method="find")`（或`"wait"`）只是換呼叫方式，不是換檢查範圍——若原本的呼叫有帶 `region=`（PokeCard 兩帳號各自綁定 516×965 子區域是常態），新寫法必須照抄同一個 `region=` 參數。`pic_click()`的`region`預設`None`會退回`SCREEN`（全螢幕），漏寫這個參數在單帳號腳本上可能只是效能浪費，但在**同時操作多個帳號視窗**的腳本上（PokeCard 是典型案例）會讓檢查誤命中別的帳號視窗、產生錯誤的正向判定，比原本的裸`region.exists()`更危險，且會讓「失敗才截圖」这個機制在最該觸發的情境下失效。轉換完成後務必核對每一筆新呼叫是否還帶著原本的`region=`。

### 適用範圍提醒

`pic_click()`/`CapturePic()` 都在四支腳本共用的 `libs/common.py` 裡，不是 PokeCard 專屬——Nikke/GF2/GF 只要有「確認畫面元素存在、不點擊」的檢查點，都適用同一套判斷準則。

### 已知案例

- PokeCard `PersonalEnterSelfPVP()` 的 `Enter_PVP` FLOW 步驟（`PokeCard.py` 約 711-716 行），2026-09-17 已套用。

---

[158-177]
### 問題

多個症狀在同一段時間窗內出現時，很容易忍不住把它們編成一個「有頭有尾」的因果故事（A導致B、B導致C），因為這樣敘事上比較完整、比較有掌控感。但**時間上接近不等於機制上有關聯**——尤其在PokeCard這種本來就有多層獨立機制（畫面辨識、排程、跨帳號飢餓、外部workaround）同時運作的系統裡，真正的因果關係需要log證據支持，不能只憑「剛好前後發生」就假設連結。把沒有證據的因果關係寫進記錄，會讓後續任何一個人（包含未來的自己）在查其中一個問題時，被迫連帶重新理解另一個問題，越理越亂。

### 修法設計原則

1. **一個症狀、一個獨立`items/todo-*.md`**——即使兩個症狀發生在同一晚、同一個process、同一次對話裡，只要沒有log證據證明其中一個直接造成另一個，就分開存檔，不合併敘述。
2. **記錄「純事實」時，不要順手夾帶因果推論**——例如「無條件重開機」這個項目只記錄「這行程式碼每次跑完都會執行、已知觸發時間點有哪些」，不延伸討論「這是否導致其他任務逾時」；如果之後真的找到直接證據（例如log明確顯示A的副作用直接造成B），才另外補一句「已確認A與B的因果關係，見xxx」，而不是在證據薄弱時就先寫一個聽起來合理的故事。
3. **如果兩個症狀真的同時發生但目前確認無關，要明確寫一句「這次剛好都發生在同一晚，不代表兩者有因果關係」**——不寫這句，讀者會預設兩者相關；寫了，才是誠實反映目前的證據狀態。
4. **STATE.md的待辦索引表，一列對應一個`items/todo-*.md`檔案，每個檔案只處理一個機制**——發現既有項目底下夾帶了另一個獨立構想（例如某個todo檔案的「待裁示」清單裡，其中一點其實是一般性的架構提案、跟該檔案的具體事故無關），要拆出來另開檔案，不要因為「反正都是待辦」就放在同一個檔案下面累加。
5. 這條方法論不要求「凡是同一晚發生的都要懷疑彼此無關」——如果log能直接證明因果鏈（例如 log 時間戳證實兩個獨立機制同時發生且缺一不可的案例），仍然可以、也應該把因果關係寫清楚。方法論5要防的是**沒有證據時就先假設有因果關係**，不是禁止所有跨問題的因果分析。

### 已知案例

- 2026-09-20：PokeCard當晚「`RunSelfPVP(5)`後無條件`RebootRemote()`」（[../../pokecard/items/todo-runselfpvp-unconditional-reboot-workaround.md](../../pokecard/items/todo-runselfpvp-unconditional-reboot-workaround.md)）與「account1卡在全螢幕強制廣告」（[../../pokecard/items/todo-backtitle-forced-ad-not-recognized.md](../../pokecard/items/todo-backtitle-forced-ad-not-recognized.md)）拆分成兩個獨立項目，各自檔案內都明確寫「兩者是獨立問題，這次剛好同一晚發生，不代表有因果關係」。
- 同一次整理裡，`todo-selfpvp-win-holo-reveal-not-recognized.md`裡一個「要不要建立通用畫面辨識失敗告警機制」的一般性構想，也從那次具體事故的待裁示清單中拆出，另開`todo-unrecognized-screen-alert-mechanism.md`。

### 適用範圍提醒

這條方法論不是PokeCard專屬，也不限於程式碼bug——任何時候要記錄/回報「同一段時間內觀察到的多個現象」，都適用同一套判準：先問「我有沒有log/程式碼證據證明這些是同一條因果鏈」，沒有就分開記錄。

---

[game-log-review 原句]

[原12]
- `[天數]`：選填，預設讀該專案 `STATE.md` 最後一列記錄的日期推算要補到今天的天數；沒有既有記錄時預設 2 天

[原27]
**步驟 0（2026-11-22 使用者：「重點是不要影響到每天排程進行的內容」）：先 grep 正式 `<X>.py` 有無 `#TMP`／`#DBG`**；有就是正式流程可能沒跑，先當第一個問題回報並記進 item，見 game-fix SKILL 開頭「最基礎運作想法」。

[原48]
8. **檢查到問題就先記錄到 item，不留到最後、查證途中不中斷問使用者**（2026-10-20 使用者裁示；2026-11-05 改為結束後統一詢問）：每發現一個問題（新症狀、既有症狀延續、非乾淨結束、迴圈上限／timeout 到達、可疑的原始碼缺陷），在查證完該問題的事實後**當場**寫進對應 item（追加或新建，規則見本步驟第 2、3 點），再往下查下一個。每個 item 的追加節固定含三段：`事實`（log／截圖／原始碼證據）、`不能說`（尚未判定的成因）、`待裁示`（需要使用者決定的事項與可行候選處理；沒有就寫「無」）。需要裁示的事**先寫進 item 的 `待裁示` 段，review 查證過程中不中斷詢問**；詢問改在整輪運行結束後統一進行（見 §5 第 2 點，2026-11-05 使用者裁示）。

[原49]
9. **同一張圖 wait-Failed ≥ 5 次、或 Start≠End 的 run，至少打開 2～3 張失敗截圖看**（檔名＝`HHMMSS_<樣板圖>.p.png`＝失敗時間；本機在 `0AutoLog\Detail\`，已封存日在 NAS `Record\Detail\`）。

[原60]
1. 讀 `commands/sikulix-maintain-checklist.md` 全部 11 組，逐條核對本輪構想有沒有踩到任一條（尤其群組 3「精準度優先於延長 timeout」、群組 5「不編因果故事」）

[原61 已刪]
2. 構想整理成「規劃」（可行選項＋各自的已知風險/陷阱）**寫進對應 item 的 `待裁示` 段**（見 §2 第 8 點），**review 過程中不中斷詢問、不動手實作**；整輪結束後依 §5 第 2 點用 AskUserQuestion 詢問，確定要做的才動手——沿用 2026-09-28 那輪「先給規劃，確定要做的才動手」的既有模式

[原62 已刪]
3. 使用者裁示要做之後，動手改程式碼前完整過一次 `sikulix-maintain-checklist.md`（不是只看有印象的幾條），比照 `commands/sikulix-maintain-method.md` 的觸發時機

[原68]
2. **運行結束後的裁示詢問**（2026-11-05 使用者裁示）：回報送出後，若有 item 的 `待裁示` 段有內容，用 `AskUserQuestion` 口語化地問使用者（像跟人講話：先一句話說發生什麼事，再問想怎麼處理，選項寫白話，不貼檔名、樣板編號、技術術語堆疊）。沒有 `待裁示` 內容就不問。

[原69 已刪]
3. **把結論記回 item**：使用者回答後，立刻在對應 item 追加「裁示結果（日期）」一段：記使用者的選擇（原話或選項）、據此決定的下一步（fix／accept／defer），並把 `待裁示` 段標為已裁示。只記錄，不在此動手改程式碼；使用者選「修」時，另走 `/game-fix`。使用者選「其他」並自由輸入時，照原話記錄，不自行詮釋。
