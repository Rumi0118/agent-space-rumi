# Ankulua 根目錄 2 個疑似路徑錯誤產生的舊 log 檔

**狀態**：待辦（open，低優先）；2026-10-15 已依 live 逐項核對 C1–C10（見檔尾「2026-10-15 查證記錄」），兩個殘留檔仍在原處、未動，刪除／搬移待使用者決定
**發現日期**：2026-10-01

## 內容

`D:\...\Game\Ankulua\` 根目錄（不在 `0AutoLog\` 內）有兩個 2025-10-31 的檔：

| 檔 | 大小 | 內容 |
|---|---|---|
| `0AutoLog2025-10-31_Log.txt` | 1432 B | 未讀 |
| `0AutoLogGirlsFrontline_Oct_31.txt` | 74 B | 兩行：`21:04:50_GirlsFrontline: 497 min _Reboot`／`12:47:14_RebootCheck not exist` |

檔名是 `0AutoLog` 直接接檔名、少一個 `/`，推測是當時某版 `LogPath` 拼接缺分隔符所產生（**推測**；現行 `GeneralFunction.lua` 的 `LogPath = rootPath.."0AutoLog/"` 帶斜線，且 2025-10-31 之後根目錄沒有再出現同型檔案）。內容與「Reboot」有關，可能對應 RebootV4／Nox 重啟的歷史紀錄。

影響：無（只是殘留檔）。

**disposition**：open（建議 accept，除非使用者要清理）。

## 待使用者決定

- 刪除、移入 `0AutoLog\` 或維持原狀？

## 2026-10-15 查證記錄

- 本段為 live 核對結果（2026-10-15 實測）；原文各行保留不動，以本段為準。第 19 行 disposition 為 2026-10-01 原文，以本追加段為準。〔plans/ankulua-gf-stray-root-logs-audit/evidence/audit_table.md〕

### C1、C3 現況（原文成立）

- （2026-10-15 實測）`Ankulua\` 根目錄非目錄項符合 `0AutoLog*` 的只有這兩個：1432 B（mtime 2025-10-31 13:37:18）、74 B（mtime 2025-10-31 21:04:50）；74 B 檔兩行內容與第 13 行原文逐字相同。〔live_checks.txt (a)(c)〕

### C2 現值更新：1432 B 檔實際內容

- （2026-10-15 實測）33 行、CRLF 行尾；檔內新到舊，首行 `13:37:18_restartNox_Retry closing Nox.exe (3/3)`，末行 `12:33:38_RebootCheck_NoHomeIconRestart`。〔live_checks.txt (b)〕
- 行格式 `<HH:MM:SS>_<標籤>_<訊息>`；標籤計數：restartNox 16、RebootCheck 11（CheckStart 8、NoHomeIconRestart 3）、CapturePic 2、close_all_explorer_windows 2、wait_click 1、clickAnkulua 1，合計 33，無其他。〔live_checks.txt (b)〕

### C4 補充：檔名與原始碼串接寫法的對照

- （2026-10-15 實測）`common.py:41` 為 `LogPath = os.path.join(BasePath,"Ankulua","0AutoLog")`，末端無分隔符；`RebootV4.py:49` 為 `FileCheck=str(common.LogPath)+(str(Target)+"_"+月+"_"+日+".txt")`，是直接字串串接。〔live_checks.txt (e)(h)〕
- 字串運算推演（推演，非實際執行結果）：`<BasePath>\Ankulua\0AutoLog` ＋ `GirlsFrontline_Oct_31.txt` ＝ `<BasePath>\Ankulua\0AutoLogGirlsFrontline_Oct_31.txt`，與 74 B 檔檔名吻合。〔live_checks.txt (h)〕
- 另有 `str(Path 或 LogPath)+str(day)+"_Log.txt"` 樣式的寫法：現行檔 `module.py:75`、`sample.py:49`、`RebootGun.py:7`，以及 `_archived` 下多個檔（例如 `RouterFTI.py:9`、`tempV4.py:7`）；`0AutoLog2025-10-31_Log.txt` 的檔名樣式在字串運算上與此類寫法吻合，各檔 `LogPath` 是否帶尾分隔符本次未逐檔判定。現行 `common.py` 組 `LogFile` 用 `os.path.join(LogPath,"%s_%s_Log.txt"...)`（`common.py:49`、`:61`）。〔live_checks.txt (e) 補充 grep〕
- 2025-10-31 當時的 `common.py` 是否同為 `os.path.join` 未知（game repo 歷史從 2026-07-20 起），所以只寫「現行原始碼吻合」；不寫確定是哪支程式或哪個版本寫的，也不寫為何缺 `/` 的原因。〔Contract J2(e)、J3〕

### C5 補充：`LogPath` 定義位置

- （2026-10-15 實測）`LogPath = rootPath .. "0AutoLog/"` 的定義行在 `Auto1.lua:7`、`Auto2.lua:7`、`Maintain.lua:7`，不在 `GeneralFunction.lua`；`GeneralFunction.lua` 只使用 `LogPath`（第 158、170、171、182、220、266、278、320、324、334、338 行），第 158 行為 `LogPath..LogName..os.date("_%b_%d")..".txt"`。Lua 的 `LogPath` 帶尾斜線。〔live_checks.txt (d)〕

### C6 補充：現況與呼叫端狀態

- （2026-10-15 實測）根目錄目前沒有第三個符合 `0AutoLog*` 的非目錄項（只有上述兩個）。〔live_checks.txt (a)〕
- `RebootV4.py:46` 仍定義 `RankCheck`，`RebootV4.py:285` 的呼叫是被註解的行；`RebootGun.py:123` 的 `RankCheck(30,"GunNox")` 未註解，但 `RebootGun.py:6` 的 `LogPath` 是 `C:\Users\RumiV4\Nox_share\Other\Dropbox\game\Transformer\\`（帶尾分隔符，指向另一個目錄），與 `Ankulua` 根目錄無關，該檔 mtime 為 2018-10-07。現行唯一同型串接且指向 `Ankulua\0AutoLog` 的是 `RebootV4.py:49`，其呼叫被註解。〔live_checks.txt (h)〕
- 僅為事實記錄，不推論為何 2025-10-31 之後沒有新檔。〔Contract J3〕

### C7 補充：兩檔的寫法與標籤對照

- 兩個檔分屬兩種寫法：1432 B 檔檔名 `0AutoLog<日期>_Log.txt`、行格式 `<HH:MM:SS>_<標籤>_<訊息>`，與 `common.savelog`（`common.py:113` 起，組字 `時間_item_message` 並插入檔首）的格式吻合；74 B 檔檔名 `0AutoLog<Target>_<月>_<日>.txt`、行格式 `<HH:MM:SS>_<Target>: <N> min _Reboot`／`<HH:MM:SS>_RebootCheck not exist`，與 `RankCheck`（`RebootV4.py:61`、`:71`）寫入的字串吻合。兩檔皆為 CRLF 行尾。〔live_checks.txt (b)(c)(h)(h2)〕
- 1432 B 檔標籤在現行 `S`（不含 `_archived`）找得到的：`restartNox`（`RebootV4.py:115/118/126`、`Ankulua.py:83/86/92`）、`RebootCheck`＋`CheckStart`（`RebootV4.py:249`）、`RebootCheck`＋`NoHomeIconRestart`（`RebootV4.py:244`）、`clickAnkulua`（`RebootV4.py:82`、`Ankulua.py:70`）、`close_all_explorer_windows`（`RebootV4.py:187`、`Ankulua.py:48/49`）。〔live_checks.txt (h)(h2)〕
- 現行 `S` 未找到的：`wait_click`＋`Fail_<pic>` 的寫法只在 `RebootGun.py:79`（現行 `RebootV4.py`、`common.py`、`Ankulua.py` 沒有；`RebootV4.py:85` 的 `wait_click` 是被註解的呼叫）；`CapturePic`＋`CapturePic Error` 作為標籤與訊息只在 `RebootGun.py:19`（現行 `RebootV4.py:41-42`、`Ankulua.py:33` 的標籤是 `Exception`）；`Started Dropbox.`、`Dropbox.exe terminated.` 在現行 `S` 沒有（`RebootV4.sikuli/CHANGELOG.md` 記載 2026-07-31 移除 `restartNox()` 內啟動 Dropbox.exe 的行為）。〔live_checks.txt (h)(h2)〕
- 「可能對應 RebootV4／Nox 重啟」由內容標籤與命名吻合支持；2025-10-31 當時的版本與實際執行者未知，不寫成確定。〔Contract J1''-C7、J3〕

### C8 補充：影響判斷的範圍

- 本次只核了三支已知工具：`push-log.ps1`（第 3–5 行）、`game-log-query.ps1`（第 54 行）、`game-scheduler.ps1`（第 58、146、397 行；`work-script` 與 Dropbox 內兩份 sha256 相同）的路徑常數都指向 `0AutoLog`，不讀根目錄；其餘讀取者未稽核。〔live_checks.txt (f)〕
- 潛在寫入點 `RebootV4.py:49` 的 `RankCheck` 串接寫法仍在原始碼中，呼叫端狀態同 C6。第 17 行「影響：無」是 2026-10-01 的判斷，本次只確認上述範圍。〔live_checks.txt (h)〕

### 待使用者決定（沿用原選項，不替使用者決定）

- 刪除、移入 `0AutoLog\` 或維持原狀？（第 23 行原選項不變）〔本檔第 21–23 行〕
- 是否補 ankulua-gf 的 `runtime/PROCESS_LOG.md` 與 `STATE.md` 一行？本次因另有 session 正在編輯而未寫。〔Contract targets 說明〕

### 本次邊界

- 本次只核 C1–C10；2025-10-31 實際執行者與當時原始碼版本未知；game repo 歷史從 2026-07-20 起；其他讀取者未稽核；不處理 `todo-untracked-diagnostic-images.md`、`todo-wiki-ankulua-section-stale.md` 等其他 item。〔Contract J2 末段、J5〕
- 本次沒有刪除、搬移或修改兩個殘留檔與任何原始碼。〔evidence/V4_untouched.txt〕

## 2026-12-06 game-fix --all 收尾
- 依規則 8(b)（與運行無關的殘留檔封存、核對後才刪）：兩檔已複製到 `\\192.168.14.14\OldData\00 Old Game Log\ankulua-gf-stray-root-logs-2026-12-06\`，SHA256 核對一致後刪除本機原檔；Ankulua 根目錄已無 `0AutoLog*` 殘留。狀態：done。
