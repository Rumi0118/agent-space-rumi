# O1 Evidence — baseline-inventory.md

執行日期：2026-09-22
枚舉依據：`grep -n "^## \|^### \|^#### "` 對三份來源 SKILL.md 的實際輸出（執行時重新查證，非沿用 Contract 草稿數字）。

## checked（(a) 標題總數）

```
game-sikulix-run-validate/SKILL.md：14
game-sikulix-template-recapture/SKILL.md：22
game-sikulix-nikke-limited-event-recapture/SKILL.md：6
合計：42
```

與 `grep -c "^## \|^### \|^#### "` 執行時輸出完全相符（見下方各檔案 grep 原始輸出）。

---

# 檔案 1：`skills/game-sikulix-run-validate/SKILL.md`

## (b) frontmatter — 留在原地，逐字不變

```yaml
---
name: game-sikulix-run-validate
description: 改完任何一支 SikuliX 腳本後執行/驗證的 SOP——一次性測試腳本與現役腳本（folder mode 直跑 .sikuli）兩類情境，含 semaphore 確認、log 監控、結果判讀。
license: MIT
metadata:
  hermes:
    tags: [sikulix, game-automation, run, validate, test, skl, pokecard, semaphore]
    category: dev
    related_skills: [game-sikulix-index, game-sikulix-screen-capture]
---
```

## (c) 版本沿革區塊（H1 與第一個 `## ` 之間）— 留在原地，逐字不變

第 14 行：`> **用途：改完 SikuliX 腳本後要執行/驗證時使用。**`

純用途宣告 tagline，不含版本號/案例/沿革紀錄，判定為「留在原地」。

## (d)「適用範圍/觸發條件」（第 16-27 行）— 留在原地，逐字不變

- 情境判斷表格：情境 A（一次性測試腳本：建 .sikuli → 打包 .skl → 執行 → 清除）／情境 B（直接執行 PokeCard：無 .skl，直接對 .sikuli 執行）
- 補充一句：GF2/Nikke/RebootV4/Ankulua/Bahamut 改完直接跑 folder mode（`runsikulix.cmd -r ..\Xxx.sikuli`），不再打包 .skl
- 只是判斷準則，沒有夾帶完整方法論或案例，整段留在原地

## (a) 標題內容（14 個，全部「待搬遷」，grep -n 原始輸出行號如下）

```
16:## 適用範圍/觸發條件   （= (d)，留在原地，不計入待搬遷）
29:## 情境 A：一次性測試腳本
31:### A-1 建測試腳本
55:### A-2 打包成 .skl
74:### A-3 執行
86:### A-4 清除（一次性測試用完必做）
100:## 情境 B：直接執行 PokeCard
104:### B-1 前置確認
114:### B-2 執行（背景）
140:### B-3 監控主 log
160:### B-4 深度 debug：detail log 是 step 級真相
182:### B-5 現場觀察 SOP（fail 瞬間截圖對比）
215:## Semaphore 鎖（點擊/操作腳本必讀）
236:## 邊界與禁止事項
```

（(a) 待搬遷標題共 13 個，不含 16 行的「適用範圍/觸發條件」——該標題屬於 (d)，已判定留在原地）

### 待搬遷內容清單

1. **情境 A：一次性測試腳本**（開場表格已在 (d)，此為分節標題，無額外內容）
2. **A-1 建測試腳本**：`.sikuli\.py` 建立路徑與命名限制（不可撞名 RebootV4/GF2/Nikke/PokeCard）；完整 python 骨架程式碼區塊（`common.init_paths`/`common.CapturePic`）；`CapturePic` 存檔路徑規則（`Ankulua\0AutoLog\Detail\<item前22字元>.png`）；檔名前綴 22 字元截斷限制；點擊操作需先加 semaphore 的提示
3. **A-2 打包成 .skl**：`Compress-Archive` PowerShell 程式碼區塊；「這台機器無 zip 指令」備註；`.bat` 範例程式碼區塊；**陷阱**：`cd /d` 不能省（跨磁碟機不會切換，`GF2.bat`/`Nikke.bat`/`ClaudeAllowOnce.bat` 是舊寫法靠雙擊啟動才沒問題）
4. **A-3 執行**：PowerShell 執行程式碼區塊（`Set-Location`+`cmd.exe /c`+log 重導向）；判讀準則（log 出現 `[init_paths] Initialized for project '<Name>'`）；截圖結果路徑與 Read 工具確認
5. **A-4 清除**：`rm -f`/`rmdir` 逐檔清除程式碼區塊；**陷阱**：`rm -rf` 被 permission-lifecycle hook 擋，改逐檔；`common.init_paths` 額外留存的 log 檔案提醒
6. **情境 B：直接執行 PokeCard**：全部腳本已改 folder mode 說明
7. **B-1 前置確認**：semaphore 檢查 PowerShell 程式碼區塊（`RemoteRun_lock.txt`）；「不空閒時不要強行執行」規則
8. **B-2 執行（背景）**：**已知案例**（2026-08-11 實測）「穩定寫法」PowerShell 程式碼區塊（`cmd /c` + `run_in_background: true`）；**陷阱**：`Start-Process cmd.exe /c ... -WindowStyle Hidden/Minimized` 實測靜默失敗（cmd return exit 0 但 java process 未啟動）；判定啟動成功準則（3-5秒內 java process 增加2-4個、detail log 建立）；失敗排查（semaphore 被佔用／`llm-wiki/wiki/game-automation-system.md` 空白IDE搶焦點）；預期時間（RunSelfPVP(5) 約30-60分鐘，實測~38分鐘完成5勝）
9. **B-3 監控主 log**：主 log 路徑 PowerShell 程式碼區塊；**RunSelfPVP並行化驗證重點**（交錯出現、正常序列、正常完成訊號）；**異常判讀表格**（`home`持續出現→BackTitle卡住；`selfpvp_sX timeout`→畫面過渡超時；`unknown stage`→detect_stage返回-1）
10. **B-4 深度 debug：detail log 是 step 級真相**：主log/detail log 差異說明；detail log 訊號清單（`run <step>`/`check <step>`/`<step> fail`/`[pic_click][exist]`/`[pic_click][wait]`）；判讀關鍵（畫面已到但log說fail→timeout不夠；畫面沒到→前step click未生效或樣板圖失效）；`detect_stage`副作用說明（深到淺執行每個step的action，非只檢查）
11. **B-5 現場觀察 SOP（fail瞬間截圖對比）**：「觸發式截圖」5步驟流程；截圖工具（`capture-screen.ps1`）；CRD視窗確認提醒（本機截圖抓本機桌面的隱性失敗風險，連結`game-automation-system.md`「SikuliX截圖的隱性失敗」）；**已知案例＋陷阱**（2026-09-22 踩過一次坑，改用marker字串比對浪費一輪監控）；觸發判斷 bash 程式碼區塊範本；**陷阱詳述**：`awk -v`對含反斜線marker字串的跳脫序列吞噬問題（**已知案例**：2026-09-22實測7230行log，marker在第1行卻因bug整份印出，`tail -1`抓到7小時前舊事件）；log是prepend式（非append）的說明；行數差判斷新增內容的做法（`N0=$(wc -l...)`）
12. **Semaphore鎖（點擊/操作腳本必讀）**：純截圖不需要鎖；鎖檔位置；測試腳本取鎖寫法 python 程式碼區塊（`Semaphore(...,"wait"/"lock"/"release")`+`finally`）；PokeCard.py 已內建 semaphore 邏輯備註
13. **邊界與禁止事項**：5條bullet清單（.bat加/d；純截圖不需鎖點擊操作需鎖；測試腳本殘留用完必清；PokeCard不建.skl；執行期間不動遠端桌面視窗）

---

# 檔案 2：`skills/game-sikulix-template-recapture/SKILL.md`

## (b) frontmatter — 留在原地，逐字不變

```yaml
---
name: game-sikulix-template-recapture
description: SikuliX 遊戲自動化腳本（Nikke.py/GF2.py）或它們操作的本機瀏覽器頁面（例如 Nikke.py 的 Balalink() 開啟的 blablalink.com）裡，畫面/網站改版導致寫死比對用的樣板圖片（.png）失效時，重新截圖、找出正確導航路徑、裁切新樣板圖、寫回腳本並部署的通用 SOP。當某功能 log 裡持續 Not Found、或某個統計數字（如訪問計數）一直卡在初始值不動、明顯沒生效時使用。限時活動專屬的觸發條件與案例在 game-sikulix-limited-event-recapture，那份 SOP 的機制部分完全引用本 skill。
license: MIT
metadata:
  hermes:
    tags: [sikulix, game-automation, nikke, gf2, screenshot, template-matching, ui-change, blablalink]
    category: dev
    related_skills: [game-sikulix-screen-capture, game-sikulix-skl-deploy, game-sikulix-limited-event-recapture]
---
```

## (c) 版本沿革區塊 — 待搬遷（搬去 `sop-template-recapture.md` 開頭當「版本沿革」章節）

第 14 行 `>` blockquote（單行，內容完整）：

> **狀態：v0.2.0。2026-07-29 補充三件 NIKKE 問題（`MissionSpe()` 樣板重抓/誤點修復、`Balalink()` 登入 session 過期）處理過程中發現的通用經驗：§1 執行偵察腳本的地雷、§1 避開 CapturePic race condition 的做法、新增 §4.5 未知彈窗排查、§6.3 新增第三種裁圖失效模式（鄰近元素誤點）。v0.1.0 從 `game-sikulix-limited-event-recapture` v0.2.0 抽出通用機制部分建立，用 NIKKE `Balalink()` 當作第一個非限時活動案例驗證過一輪。**

含具體版本號（v0.1.0/v0.2.0）、日期（2026-07-29）、章節異動紀錄（§1/§4.5/§6.3）、案例引用（MissionSpe/Balalink）——判定為「待搬遷」，因為是方法沿革紀錄，不是純觸發判斷。

## (d)「適用範圍/觸發條件」（第 16-42 行）— 拆成兩部分

### (d-1) 第 16-24 行 — 留在原地，逐字不變

- 開場段落：畫面/網站改版導致樣板圖比對失敗的說明（含「log沒有Exception但功能沒做到」失效模式提醒）
- 「觸發時機」bullet list（4條）：log持續Not Found／統計數字卡在初始值／使用者描述／**先確認不是限時活動情境**（指向`game-sikulix-limited-event-recapture`）

### (d-2) 第 26-42 行 — 待搬遷（搬去 `sop-template-recapture.md`，兩段完整方法論，各自 `**⚠️ ...**` 粗體起頭，非獨立 `### ` 標題）

**方法論 1：「進入本 SOP 前必做：先排除 timeout 太短誤判為圖片失效」**（第 26-36 行）
- `region.exists(img, timeout)` 回傳 None 的兩種原因說明
- CRD+MUMU環境特別容易踩坑的背景（畫面過渡30-60秒，daily reset後55+秒）
- 3步排除法（拉大timeout2-3倍重跑→找到則是timeout問題→仍找不到才進SOP）
- **已知案例**（2026-08-11 PokeCard selfpvp s2）：`pvp_private_pvp_btn.png`被誤判失效，根因`region.exists(...,45)`timeout太短，改90s後5/5勝利完成

**方法論 2：「`common.pic_click()` 的 `sec=0` 預設值陷阱」**（第 38-42 行）
- `sec`參數預設值0的行為說明（`method="exist"`分支只在找到時才`sleep(delay)`，找不到直接return，delay對失敗路徑無效）（2026-09-10新增）
- 排查方法：`grep -n "sec=0\b"`列候選＋檢查前一步是否觸發轉場
- **已知案例**（2026-09-10 PokeCard F10延伸）：`friend_click()`裡`common.pic_click("1780562096236.png", sec=0, delay=3, region=region)`，22次檢查0次成功，改`sec=30`解決；備註此坑不是PokeCard特有，三支腳本共用`common.pic_click()`都可能踩到

## (a) 標題內容（22 個，全部「待搬遷」，grep -n 原始輸出行號如下）

```
16:## 適用範圍/觸發條件   （= (d)，混合去留，見上方 d-1/d-2 拆分）
44:## 背景知識：為什麼不能直接跑正式腳本去截圖
54:## 執行流程（SOP）
56:### 0. 前置依賴：畫面來源決定要不要 CRD/semaphore
65:### 1. 建一次性偵察腳本（遠端遊戲畫面情境）
141:### 1b. 本機瀏覽器情境的截圖與操作技巧（2026-07-26 Balalink 案例新增）
183:### 2. 首頁座標系統
187:### 3. 精確讀座標的技巧：Grid Overlay 裁圖
220:### 4. 導航技巧：分階段等待 + 探測式截圖
228:### 4.5 偵察卡住時，先排查「有沒有不明彈窗擋畫面」（2026-07-29 新增）
240:### 5. ⚠️ 重要：正式腳本的點擊機制跟偵察腳本不一樣
246:### 6. 裁切正式樣板圖：找出正確的語意對照，範圍要收窄到「純可點擊區域」
248:#### 6.1 先看舊圖，不要純猜流程
256:#### 6.2 「存在確認用」的變數沒有直接對應時怎麼辦
264:#### 6.3 裁圖範圍要收窄到純可點擊區域內（實戰踩過的坑）
278:#### 6.4 裁圖與命名的具體做法
302:### 6.5 寫回前先用一次性 findAll 驗證腳本確認新樣板圖能用（2026-07-26 Balalink 案例新增）
328:### 7. 寫回正式檔案 + 部署（含實戰踩到的檔案鎖地雷）
336:#### 7.1 `Compress-Archive` 打包時目標 `.py`「being used by another process」
349:#### 7.2 git commit 前務必檢查 `git status`，排除不相關的並行異動
358:## 邊界與禁止事項
376:## TODO（尚未實測，之後補上）
```

（(a) 待搬遷標題共 21 個，不含 16 行——該標題已在 (d) 單獨拆分處理）

### 待搬遷內容清單

1. **背景知識：為什麼不能直接跑正式腳本去截圖**：`Nikke.py`/`GF2.py`裸執行try/finally區塊說明；正確做法（手動複製`EnterGame()`/`LoginCheck()`/`BackTitle()`/`GetRewardClick()`/`CloseLevelUpBuy()`/`ExitAPP()`函式，`savelog`改`common.savelog`）；**陷阱**：手動複製非即時引用，需每次對照最新`Nikke.py`；本機瀏覽器情境不受此限制的說明
2. **執行流程（SOP）**：分節標題，內容在子章節
3. **0. 前置依賴**：CRD/semaphore 情境（依賴`game-sikulix-screen-capture`的`OpenRemote()`/`CloseRemote()`+`RemoteRun_lock.txt`）vs 本機瀏覽器情境（不需semaphore，但要先確認無正式排程在跑：檢查`RemoteRun_lock.txt`+`tasklist`）；部署走`game-sikulix-skl-deploy`skill備註（§7有額外踩雷）
4. **1. 建一次性偵察腳本**：`.sikuli\.py`骨架完整python程式碼區塊（`init_paths`+`addImagePath`+複製函式+semaphore wait/lock/try-finally/release）；**陷阱**（2026-07-29新增，3條）：(1) 不要用Bash呼叫`cmd.exe /c`（Git Bash會誤判`/c`為路徑轉換）；(2) `cd`不會跨磁碟機切換，正確做法用PowerShell`Set-Location`+絕對路徑呼叫`runsikulix.cmd`程式碼區塊；(3) stdout有buffering，log行數判斷不可靠，改用`tasklist`+輪詢截圖檔案；**截圖存證改用capture()+shutil.move**（2026-07-29新增，避開`CapturePic`共用`Detail`資料夾race condition，已實測撞過`CapturePic Error: [Errno 13] Permission denied`）python程式碼區塊；log檔存放位置提醒（不寫D:\根目錄，寫scratchpad）；每輪清理提醒
5. **1b. 本機瀏覽器情境的截圖與操作技巧**（2026-07-26 Balalink案例新增）：PowerShell開瀏覽器全螢幕截圖程式碼區塊；「本機真正登入Chrome」說明；P/Invoke滑鼠模擬程式碼區塊（`AppActivate`+`mouse_event`點擊+滾輪）；**陷阱**：`mouse_event`的`dwData`參數須宣告`int`不是`uint`（負數往下滾會轉型報錯，實測踩過）；`SendKeys`對某些網站虛擬捲動容器無效的備註
6. **2. 首頁座標系統**：截圖是實際螢幕像素非縮放預覽圖，座標可直接用於`click(Location(x,y))`
7. **3. 精確讀座標的技巧：Grid Overlay裁圖**：做法說明（放大2-5倍+疊格線+座標標籤）；完整PowerShell程式碼區塊（`System.Drawing`裁圖+畫格線+存檔）；**陷阱**：要用PowerShell工具直接跑，不要包在Bash雙引號字串裡轉呼叫（實測撞過`op_Multiply`找不到的錯誤）
8. **4. 導航技巧：分階段等待+探測式截圖**：過場動畫問題說明；「不確定要等多久」處理法（同一輪連續截多張不同延遲的圖，實測某些轉場需等15秒）；「賭錯方向」處理法（不要走側邊選單清單頁捲動，改直接點大廳橫幅入口）；relaunch耗時提醒（本機瀏覽器情境不受此限制）
9. **4.5 偵察卡住時，先排查「有沒有不明彈窗擋畫面」**（2026-07-29新增）：**已知案例**（實戰中一session撞到兩種未知彈窗：公告/促銷彈窗、說明/資訊彈窗見§6.3第三種失效模式）；排查與處理3步驟（截圖確認→持有semaphore鎖時可手動點掉彈窗→這只是臨時排除非正式修復）
10. **5. ⚠️ 重要：正式腳本的點擊機制跟偵察腳本不一樣**：`common.pic_click()`比對範圍內隨機選點擊座標的機制說明；偵察腳本固定座標點擊 vs 正式腳本必須換成`pic_click(pattern)`的對照
11. **6. 裁切正式樣板圖**：分節標題，內容在子章節
12. **6.1 先看舊圖，不要純猜流程**：方法說明（打開失效前舊圖直接看內容）；**已知案例A**（限時活動情境，NIKKE MissionSpe，WAVE TO YOU→PROJECT MATIS，詳見另一skill的9個變數語意對照表）；**已知案例B**（非限時活動情境，NIKKE Balalink，2026-07-26）：`1778036599062.png`/`1778036671190.png`舊樣板圖語意、blablalink.com 2026-07-23前後改版、新按鈕座標（x:1198-1288, y:522-556）、裁圖語意對應維持不變的具體說明
13. **6.2「存在確認用」的變數沒有直接對應時怎麼辦**：判準2條（必定可見+點擊無副作用）
14. **6.3 裁圖範圍要收窄到純可點擊區域內**（實戰踩過的坑）：3種失效模式（裁到超出按鈕邊界／裁到超出實際格子hitbox／裁圖範圍太靠近鄰近但不相關元素——2026-07-29新增第三種）；修正做法4步驟；**已知案例**：NIKKE `MissionSpe()`的`PROJECT MATIS`活動標題圖，原裁「PROJECT」文字行跟「(i)」說明按鈕僅15px間距誤點，改裁「MATIS」文字行拉開到35px以上解決
15. **6.4 裁圖與命名的具體做法**：裁圖存檔位置規則；檔名沿用毫秒時間戳（`[DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()`）；完整PowerShell `Crop-Save`函式程式碼區塊；裁完用Read逐一檢查2項準則
16. **6.5 寫回前先用一次性findAll驗證腳本確認新樣板圖能用**（2026-07-26 Balalink案例新增）：完整python驗證腳本程式碼區塊（`find_all`比對，`savelog`比對數量）；「比對數量>0才動手寫回」原則；本機瀏覽器情境划算的備註；驗證腳本本身也要清理的提醒
17. **7. 寫回正式檔案+部署**（含實戰踩到的檔案鎖地雷）：換樣板圖檔名的做法；**只換使用者指定的變數/範圍**的邊界原則；限時活動情境同步更新`XxxEndDate`；走`game-sikulix-skl-deploy`SOP（backup→Compress-Archive→驗證→git commit→push）
18. **7.1 `Compress-Archive`打包時目標`.py`「being used by another process」**：症狀描述；**已知案例＋根因**（已重複發生兩次以上，`Get-CimInstance Win32_Process`查`CommandLine`發現是沒帶`-r`參數的空白SikuliX IDE，`RebootV4`排程重啟機制偶爾觸發空白IDE）；處理流程5步驟（確認production未壞→用`.skl.bak`還原→用`tasklist`+`Get-CimInstance`確認可疑行程→**終止行程前一律先問使用者確認**→重跑打包→驗證清理）
19. **7.2 git commit前務必檢查git status，排除不相關的並行異動**：這個repo是活著在跑的背景說明；常見無關異動清單（3項）；**一律只add這次真正改到的檔案，絕對不要`git add -A`**原則
20. **邊界與禁止事項**：完整bullet清單（共12條，含：不要import Nikke/GF2；不要把固定座標搬進正式程式碼；不要走側邊選單捲動路線；不要在轉場動畫播完前截圖判斷；不要純從呼叫順序猜變數用途；裁圖範圍不要只求看起來包住文字；偵察/驗證腳本用完要清乾淨；不要不問自取變數化其他圖檔；`Compress-Archive`撞檔案鎖不要略過原因重試；終止行程一律先問使用者確認；git commit前一定要看`git status`；`mouse_event`的`dwData`宣告用`int`；裁圖要額外確認跟鄰近元素的安全距離；偵察腳本卡住先排查未知彈窗）
21. **TODO（尚未實測，之後補上）**：2項（GF2.py對應版本尚未探勘；§6.5驗證腳本helper化構想）

---

# 檔案 3：`skills/game-sikulix-nikke-limited-event-recapture/SKILL.md`

## (b) frontmatter — 留在原地，逐字不變

```yaml
---
name: game-sikulix-nikke-limited-event-recapture
description: Nikke.py 裡，限時活動每次改版畫面都不同，導致寫死的樣板圖片（如 MissionSpe 那組變數）比對失敗時，重新遠端連線截圖、找出新活動的正確導航路徑、裁切新樣板圖、寫回腳本並部署的完整流程。當某個限時活動的 EndDate 已過期、或使用者說「活動改版了要重抓圖」時使用。實際重抓圖的通用機制在 game-sikulix-template-recapture，本 skill 只補充限時活動這個情境專屬的判斷。
license: MIT
metadata:
  hermes:
    tags: [sikulix, game-automation, nikke, screenshot, crd, event]
    category: dev
    related_skills: [game-sikulix-template-recapture, game-sikulix-screen-capture, game-sikulix-skl-deploy]
---
```

## (c) 版本沿革區塊 — 待搬遷（搬去 `sop-nikke-limited-event-recapture.md` 開頭當「版本沿革」章節）

第 14-16 行，兩段 `>` blockquote：

> **狀態：v0.4.0，通用的樣板圖重抓機制已抽出到 `game-sikulix-template-recapture`（2026-07-26，用 NIKKE `Balalink()` blablalink.com 改版案例驗證過抽出後的新 skill 好用）。本 skill 現在只保留「限時活動」這個情境專屬的內容：觸發條件、MissionSpe 案例、活動導航的特殊風險。實際重抓圖的完整 SOP（偵察腳本、grid裁圖、pic_click機制、部署踩雷）都在 `game-sikulix-template-recapture`，本 skill 只補充限時活動這個情境獨有的判斷，兩者搭配使用。本 skill 為 Nikke 專用；GF2 若遇到限時活動改版，另立獨立 SKILL 處理。**
>
> NIKKE 的 PROJECT MATIS 活動已完整實戰驗證一輪（含裁圖、寫回、部署、兩次 Dropbox 檔案鎖排查）。

含具體版本號（v0.4.0）、日期（2026-07-26）、抽出歷史、PROJECT MATIS實戰驗證狀態——判定為「待搬遷」。

## (d)「適用範圍/觸發條件」（第 18-27 行）— 留在原地，逐字不變

- 開場段落：`Nikke.py`限時活動函式（如`MissionSpe()`）改版導致樣板圖失效的說明
- 「觸發時機」bullet list（3條）：`XxxEndDate`過期／使用者描述／log大量Not Found
- 範圍限定句：只涵蓋限時活動情境，其他情境改看`game-sikulix-template-recapture`
- 只是判斷準則，沒有夾帶完整方法論，整段留在原地

## (a) 標題內容（6 個，全部「待搬遷」，grep -n 原始輸出行號如下）

```
18:## 適用範圍/觸發條件   （= (d)，留在原地，不計入待搬遷）
29:## 執行流程
35:### 限時活動特有：先看舊圖找語意對照（案例：NIKKE MissionSpe，WAVE TO YOU → PROJECT MATIS）
56:### 限時活動特有：活動導航風險
60:## ⚠️ TODO（尚未實測，之後補上）
64:## 邊界與禁止事項
```

（(a) 待搬遷標題共 5 個，不含 18 行）

### 待搬遷內容清單

1. **執行流程**：沿用`game-sikulix-template-recapture`通用SOP §0-§7的說明；補充範圍聲明
2. **限時活動特有：先看舊圖找語意對照**（案例：NIKKE MissionSpe，WAVE TO YOU→PROJECT MATIS）：**已知案例＋完整9變數語意對照表**（`MissionSpeIcon`/`MissionSpeEnterPage`/`MissionSpeMission`/`MissionSpeMissionEnter`/`MissionSpeMissionRepeat`/`MissionSpeChallenge`/`MissionSpeDailyGet`/`MissionSpeDailyGetCheck`，逐一列出舊圖內容與推論角色）；「新活動沒有DailyGet對應功能時直接跳過不動」的判斷準則；「存在確認用」變數判準指向`game-sikulix-template-recapture`§6.2
3. **限時活動特有：活動導航風險**：不要走側邊選單捲動路線的提醒；**已知案例**：PROJECT MATIS橫幅在大廳右下角跟「作戰出擊」按鈕分開兩塊、需用grid裁圖技巧分清楚
4. **⚠️ TODO（尚未實測，之後補上）**：1項——完整端到端驗證（`MissionSpe()`更新是靜態截圖分析+手動導航推論，還沒讓正式Nikke.py跑過一輪，等下次RebootV4觸發時看log確認）
5. **邊界與禁止事項**：完整bullet清單（共5條，含：不純從呼叫順序猜變數用途；不走側邊選單捲動路線；不不問自取變數化其他圖檔；GF限時活動改版屬範圍外另立SKILL；其餘通用禁止事項見`game-sikulix-template-recapture`不重複列）
