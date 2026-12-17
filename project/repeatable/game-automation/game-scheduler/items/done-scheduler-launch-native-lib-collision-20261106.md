# TODO — 用 game-scheduler 啟動 PokeCard 立刻結束（SikuliX 原生 DLL 載入失敗）

> 專案目標對應：PokeCard 每日收取鏈要能由排程自動跑完。這項是「排程啟動後腳本根本沒進入主流程」的啟動失敗，與 BackTitle OK 對話框、battle_end 停滯等其他症狀各自獨立，沒有證據顯示相關。

## 2026-11-06 22:05 使用者回報「用 game scheduler 啟用 pokecard 又閃退」

### 事實（證據）
- 22:05:48 scheduler `Triggered PokeCard (PID=9668)`；`PokeCard_2026-11-06_Log.txt` 在 18:11:43～22:08:15 之間沒有任何新行（腳本從沒進入主流程）。
- 同日更早兩次一樣：14:08:47、14:59:57 scheduler 啟動 PokeCard，主 log 無行；使用者 15:03 手動再開才正常。
- 這三次的共同點（scheduler log）：PokeCard 啟動前 25 秒～2.5 分鐘內，scheduler 剛 `Triggered` 過別的 SikuliX 腳本（14:08:22 Ankulua；14:58:22 Ankulua；22:03:22/23 Nikke、GF2、Ankulua）。
- 22:14:10 我用與 scheduler 相同的方式（`Start-Process cmd.exe /c PokeCard.bat`，視窗 Normal）重現並把輸出導到檔案，當時 22:13:22 scheduler 剛啟動的 Nikke、GF2 JVM 仍在跑。結果 PokeCard 在 26 秒內結束（`WRAPPER_EXIT=1`），輸出是：
  - 多行 `RunTimeINIT: extractResourceToFile: /sikulixlibs/windows/libs64/<dll>` ＋ `FileNotFoundException: C:\Users\Rumi_v4\AppData\Roaming\Sikulix\SikulixLibs_201803080837\<dll>（程序無法存取檔案，因為檔案正由另一個程序使用）`
  - `RunTimeIDE: VisionProxy.dll loaded, but it might be a problem with needed dependent libraries`
  - `ERROR: Can't load IA 32-bit .dll on a AMD 64-bit platform`
  - `RunTimeIDE: *** terminating: problem with native library: VisionProxy.dll`
- 對照：22:07～22:08 我直接用 java 指令跑同一個 `PokeCard.sikuli` 能正常啟動（建立鎖檔、進 RunSelfPVP）；用 scheduler 方式啟動一支不存在的 `.sikuli` 資料夾（22:11，當時無其他 SikuliX JVM）java 與 runsikulix.cmd 正常啟動，只報「Not a valid Sikuli script project」。

### 不能說
- 不能說 22:05:48、14:08:47、14:59:57 那三次的失敗輸出就是上面這個 DLL 錯誤：那三次沒有導出輸出，只有「啟動前不久有別的 SikuliX JVM 被觸發」這個時間上的共同點。
- 不能說為什麼這次 SikuliX 要重新解壓 DLL（正常情況下它不該動已載入的檔案）；是不是與同時有別的 SikuliX JVM 在啟動有關，只有 22:14 這一次同時存在的觀察。
- 不能說這與 18:15 加的 BackTitle 3 行改動有關：失敗發生在 JVM 載入原生函式庫階段，早於 PokeCard.py 的任何一行；14:xx 兩次失敗也早於該改動。
- 不能說 Nikke/GF2/Ankulua 本身是否也有受影響（它們的 log 在 12:28 之後沒新行，原因未查）。

### 待裁示
- 這會碰 game-scheduler（走 `commands/game-shared-change-guard.md`）或 SikuliX 啟動方式，不是 PokeCard.py 的修改。候選：(a) 先只補證據：下次 scheduler 啟動 PokeCard 時把 bat 輸出導到檔案，確認是不是同一個錯誤；(b) 讓 scheduler 啟動 PokeCard 前，確認沒有其他 SikuliX JVM 剛啟動／仍在載入；(c) 先維持現況，使用者在 Nikke/GF2/Ankulua 沒在跑時手動啟動。尚未裁示。

### 我自己的殘局（已處理）
- 22:08:15 我為了診斷直接跑了真正的 PokeCard 腳本並在 60 秒時用 timeout 砍掉，留下孤兒 `RemoteRun_lock.txt`。scheduler 在 22:13:22 確認無 `java -r` 後自行清除（`Orphan lock cleared`），我沒有刪檔。我那次殺掉時遊戲停在 RunSelfPVP 起頭，尚未確認 CRD／MuMu 畫面狀態。
- 22:14:10 這次重現沒進到主流程，沒碰鎖、沒操作畫面。

### 裁示結果（2026-11-06 ~22:25）
- 使用者選「先補證據，不改排程」→ 決定：只讓 PokeCard 啟動輸出存成檔，不改 scheduler、不改 PokeCard.py。`待裁示` 已裁示。
- 做法：`SKL\PokeCard.bat` 的 runsikulix 那行加 `>> 0AutoLog\PokeCard_launch_output.txt 2>&1`，前面加一行 `echo ===== 日期 時間 PokeCard.bat start` 當分隔。原檔備份在本 session scratchpad 的 `PokeCard.bat.orig`。副作用：手動雙擊 bat 時視窗不再顯示 SikuliX 主控台輸出（輸出改在該檔）。
- 驗證（只驗到重導向會寫檔）：用 probe 副本（指向不存在的 sikuli 資料夾、輸出到暫存）執行，輸出檔收到 SikuliX 訊息。這次 probe 當時 Nikke/GF2 的 SikuliX 在跑，輸出同樣出現多行 `extractResourceToFile … 檔案正由另一個程序使用`（這次因為專案路徑不存在才結束，不是 DLL 致命錯誤）——表示「別的 SikuliX 行程在跑時，新 JVM 啟動就會碰到這個解壓錯誤」至少在 22:14 與 22:25 兩次都出現；是否一定導致 terminating 仍未知。
- 之後判讀：下次 scheduler 啟動 PokeCard 後若又閃退，讀 `0AutoLog\PokeCard_launch_output.txt` 最後一段；有 `terminating: problem with native library` 才算同一個錯，否則另開症狀。未 live 驗證前不說已解決（本項沒有修復，只是補證據）。

### 2026-11-08 /game-log-review 追加：11-07 15:06:36 一次成功的啟動
- 事實：11-07 15:06:36 scheduler `Triggered PokeCard (PID=10780)`，`PokeCard_launch_output.txt` 第一次有內容（分隔行 `===== 2026/11/07 15:06:36.98 PokeCard.bat start`），之後是正常 SikuliX 輸出（`init_paths … current game day: 2026-11-07`、CLICK／TYPE 紀錄），**沒有** `extractResourceToFile`、沒有 `terminating`。主 log 15:06:50 起跑，一路跑到 19:39 乾淨結束。這是新 bat 第一次在真實 PokeCard 上的驗證：重導向寫檔可用，且不影響 PokeCard 正常執行。
- 同一時間點 scheduler 15:03:24 才 `Triggered Ankulua (PID=3056)`、15:08:24 才報 `Ankulua finished`；該 Ankulua JVM 在 15:06:36 是否還在跑，log 沒寫，沒查證。
- 不能說：原本「別的 SikuliX JVM 在跑，新 JVM 就會撞 DLL」是否為必然——這次是時間上很近但成功啟動的一例（Ankulua 當時是否仍在跑未知）。仍不能說 11-06 14:08／14:59／22:05 三次就是同一錯誤（當時沒導出輸出）。
- 11-06 22:14 重現的錯誤與這次成功並存，目前沒有證據區分差別（有沒有同時的 SikuliX JVM 仍未知）；維持原結論：下次失敗時讀 `PokeCard_launch_output.txt`。
- 待裁示：無新增（仍等下一次失敗樣本）。

### 2026-11-08 /game-fix 追加：16:58 失敗的原因查證（32 位元 JVM 讀到 64 位元 DLL）
- 事實：
  - `PokeCard_launch_output.txt` 11-08 16:58:11 區段：`Java HotSpot(TM) Client VM 1.8.0_511`（32 位元 Oracle，`C:\Program Files (x86)\Common Files\Oracle\Java\java8path`），接著 `Problematic lib: …\SikulixLibs_201803080837\VisionProxy.dll`、`Can't load AMD 64-bit .dll on a IA 32-bit platform`、`terminating: problem with native library: VisionProxy.dll`。**這次沒有** `extractResourceToFile … 檔案正由另一個程序使用`。
  - 11-07 15:06 成功那次用的也是同一支 32 位元 JVM（`Client VM 1.8.0_511`）。
  - `%APPDATA%\Sikulix\SikulixLibs_201803080837\` 現況（讀 PE header）：VisionProxy.dll、WinUtil.dll、libopencv_core/highgui/imgproc248、liblept、libtesseract、libpng、libz 等 12 個為 64 位元（寫於 11-08 10:58:44）；JIntellitype、libopencv_java248、libopencv_features2d248、libopencv_flann248、libgcc_s_sjlj 為 32 位元（寫於 11:03:31）；`jawt.dll` 32 位元（每次 32 位元 JVM 啟動都會寫，最新 17:03:30 = 排程的 Ankulua 啟動）。資料夾內有 `1.1-MadeForSikuliX32W.txt`。
  - Java 安裝：`C:\Program Files\Eclipse Adoptium\jdk-8.0.504.1-hotspot`（64 位元 Temurin）建立於 11-05 17:43；機器層級 `JAVA_HOME` 與 PATH 第一項都指向它（用於 `project/repeatable/web-station/comic` 的 JComicDownloader）。
  - game-scheduler 的 powershell 行程（PID 10712／10732）啟動於 9/21 08:40，環境變數是 Temurin 安裝前的舊值，沒有 `JAVA_HOME`，PATH 解析到 32 位元 Oracle。`runsikulix.cmd` 有 `JAVA_HOME` 就用它、沒有就用 PATH 的 `java`。
  - 所以：新開的行程（互動 shell、IDE、其他 session）走 64 位元 Temurin；排程器開的走 32 位元 Oracle。兩者共用同一個 SikuliX 原生函式庫資料夾。
  - Ankulua 主 log 最後一行是 10:33:51，之後排程器每 5 分鐘仍 `Triggered Ankulua`（17:03:26 為止）。
- 不能說：
  - 不能說誰在 11-08 10:58:44 跑了 64 位元 SikuliX（沒有該時間點的行程紀錄）。
  - 不能說 Ankulua 沒新 log 就是同一個 DLL 錯誤（沒有它的啟動輸出）；Nikke 11:24 有 log，在 10:58 的 64 位元覆蓋之後，所以「10:58 之後所有 32 位元啟動都失敗」也不成立，混合狀態與各次啟動的關係未釐清。
  - 不能說 11-06 22:14 的錯誤（64 位元 JVM 讀 32 位元 DLL，伴隨檔案使用中）與本次是同一個機制的證據已足；方向相反，只是同一個共用資料夾、兩種位元的症狀。
- 待裁示（已裁示，見下）：候選 (1) `runsikulix.cmd` 鎖定 32 位元 Java＋清函式庫資料夾；(2) 只清資料夾；(3) 全部改 64 位元。

### 裁示結果（2026-11-08）
- 使用者原話：「先試試看用 64位元的 如果可行就都用新的就好」。
- 決定：先清掉壞掉的 SikuliX 函式庫資料夾，用 64 位元 Temurin 單跑 PokeCard（函式庫由 64 位元 JVM 重新解開）；**實跑成功**後才把 SikuliX 啟動固定成 64 位元，讓排程器那支舊環境的行程也用同一支 Java；**不成功**就回報並退回 32 位元方案，不自行再選。不改 PokeCard.py、不改 game-scheduler.ps1。

### 實作與驗證記錄（2026-11-08 17:08～17:14，/game-fix）
- 改動（只有這一處，PokeCard.py／game-scheduler.ps1／common.py 都沒動）：`SKL\runsikulix.cmd` 在 `SETLOCAL` 後加 REM 註解與 `set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-8.0.504.1-hotspot"`。所有 bat 都經過這支，所以不管從排程器（舊環境、PATH 指向 32 位元）、終端機或 IDE 開，一律走 64 位元 Temurin。修改前原檔與壞掉的函式庫資料夾備份在 `D:\GameKnownGood\runsikulix_cmd\2026-11-08_1710\`（含 KNOWN-GOOD.txt）。還原：把備份的 `runsikulix.cmd` 複製回 `SKL\`。
- 同時把 `%APPDATA%\Sikulix\SikulixLibs_201803080837` 清掉讓 64 位元 JVM 重新解開。
- 驗證（實測）：
  1. 清資料夾後用 64 位元 Java 跑測試腳本（截 120x120 圖再用 `exists` 比對自己）：`ARCH=64`、`VISION_FOUND=True`、exit 0。
  2. 套用 pin 後模擬排程器舊環境（清掉 `JAVA_HOME`、PATH 去掉 Adoptium，`where java` 指向 32 位元 Oracle）：`runsikulix.cmd` 仍啟動 64 位元，`VISION_FOUND=True`、exit 0。
  3. **排程器真實觸發**：17:13:24 `Triggered Ankulua (PID=1468)`，java 行程執行檔為 `Eclipse Adoptium\...\java.exe`（64 位元），`Ankulua_2026-11-08_Log.txt` 17:13:41 `Script start` → 17:13:53 `Script done` → 鎖已刪、沒有殘留 java。這是排程器環境下 SikuliX 實際啟動並跑完的一次。
  4. 函式庫資料夾現在 17 個 DLL 全是 64 位元（含 VisionProxy.dll、jawt.dll）。
- 順帶證實：Ankulua log 10:33:51 之後到 17:13 之間沒有新行，與「排程器開的 SikuliX 腳本被壞掉的函式庫擋住」時間吻合（Ankulua 在這段時間每 5 分鐘被觸發）。啟動輸出當時沒導出，僅是吻合，不是直接證明。
- **尚未 live 驗證**：排程器（托盤）實際啟動 **PokeCard** 並跑進主流程。PokeCard 是手動觸發、一輪數小時，我沒有自己啟動遊戲；下次你從托盤開 PokeCard 後，讀 `0AutoLog\PokeCard_launch_output.txt` 最後一段，`+++ running this Java` 之後應該是 `OpenJDK 64-Bit Server VM (Temurin)`，且沒有 `terminating: problem with native library`。在那之前不說 PokeCard 這條「已修復」。
- 副作用／風險：(a) Temurin 若日後被解除安裝或升級改路徑，`runsikulix.cmd` 會印 `JAVA_HOME specified but not useable` 並退回 PATH 的 java（可能又變 32 位元，函式庫再混）；(b) 如果沒有 `JAVA_HOME` 的機器上（例如遠端）用同一份 SKL 也會被固定到這個路徑；(c) 所有 SikuliX 腳本（Nikke／GF2／Ankulua／Bahamut／RebootV4）這次起都用 64 位元，除了 Ankulua 17:13 那一次外尚未各自實跑觀察。
- 清理：測試腳本與截圖已刪（scratchpad）；PokeCard.py 沒有為本項新增 `#DBG`／`#TMP`；沒有殘留 java／鎖。
- 狀態：`待裁示` 已裁示並依裁示執行（64 位元可行，所以全面改用）。

### 2026-11-08 /game-log-review 追加：PokeCard 經排程器在 64 位元下跑完一輪
- 事實：
  - `PokeCard_launch_output.txt` 最後一段（`+++ running this Java` 之後，檔內約第 2218 行起）是 `OpenJDK 64-Bit Server VM (Temurin)(build 25.504-b01)`，這一段之後沒有 `terminating: problem with native library`。檔內較前面（約第 2216 行）仍留著釘版本前的 `problem with native library: VisionProxy.dll`。
  - 排程器 18:25:40 `Triggered PokeCard`（PID 11648）→ 主 log 一路寫到 22:09:12 `RunPoolNew COMPLETE target=limit` → `GREEN LIGHT complete run`，約 3 小時 44 分。同日 16:58:11 的一次 `PokeCard.bat start` 是釘版本前的那次失敗啟動（launch output 第 2207 行）。
  - 上一節寫的「**尚未 live 驗證**：排程器實際啟動 PokeCard 並跑進主流程」這條，現在有一次對應的 live 觀察（PokeCard，Temurin 64 位元，排程器觸發，跑進主流程且到完整結束）。
- 不能說：
  - 只有一次觀察；不能說「之後都不會再閃退」。
  - Nikke／GF2／Bahamut 在釘 64 位元後各自的排程器啟動，本次沒有逐一確認（同日 Nikke log 到 23:11、GF2 到 23:03 有寫入，但沒對應檢查它們的啟動輸出）。
  - 上一節列的三個副作用／風險（Temurin 被移除或換路徑、其他機器共用同一份 SKL）沒有被這次觀察排除。
- 待裁示：無。

## 裁示結果(2026-11-09,item 狀態盤點)
- 事實:11-08 18:25:40→22:09:12 排程啟動的 PokeCard(Temurin 64 位元)跑完,啟動輸出沒有 native-lib 錯誤。只有 PokeCard 一輪;Nikke／GF2／Bahamut 在 64 位元下尚未個別觀察。
- 使用者選「先收尾,之後有問題再開新項目」→ 決定:accept(本項目收尾),之後若有 native-lib 類錯誤另開新 item。收尾依據是一輪實跑,不代表其他遊戲已驗證。

## 2026-11-24 /game-fix --all pokecard 重新判定
- 11-09 使用者已選「先收尾，之後有問題再開新項目」（見上方「裁示結果」）。11-22、11-23 兩天排程啟動的 PokeCard 都跑完整輪（`GREEN LIGHT complete run` 11-22 18:02:07、11-23 18:22:10）。
- 依使用者 11-09 裁示收尾，檔名改 `done-`。Nikke／GF2／Bahamut 在 64 位元下尚未個別觀察，這件事沒有改變，有 native-lib 類錯誤時另開新 item。

## 2026-12-01 搬移紀錄（/game-log-review pokecard，規則 8）
- 自 `pokecard/items/` 搬入本專案：症狀是排程器啟動 SikuliX JVM 撞原生 DLL，修法落在共用的 `SKL\runsikulix.cmd`（影響 Nikke／GF2／Ankulua／PokeCard 的啟動），不是 PokeCard.py。
- 內文原樣保留；pokecard `STATE.md` 的連結已改指向本檔。
