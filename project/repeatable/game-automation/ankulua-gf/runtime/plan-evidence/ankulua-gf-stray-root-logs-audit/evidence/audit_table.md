# O1 audit table（checked = 10；基準 B-item，item 23 行）

證據錨點：LC＝`evidence/live_checks.txt`（段名 (a)…(h)、(h2)）。路徑常數 A／S 見 Contract。

| # | item 原文片段 | live 核對 | disposition（J1）與理由 |
|---|---|---|---|
| C1 | 第 8 行 `Ankulua\` 根目錄（不在 `0AutoLog\` 內）有兩個 2025-10-31 的檔 | LC(a)：根目錄非目錄項符合 `0AutoLog*` 的只有 `0AutoLog2025-10-31_Log.txt`（1432 B，mtime 2025-10-31 13:37:18）與 `0AutoLogGirlsFrontline_Oct_31.txt`（74 B，mtime 2025-10-31 21:04:50）；`find … -name '0AutoLog*'` 另列出目錄 `0AutoLog` 本身（正常） | **accept**：原文成立 |
| C2 | 第 12 行 `0AutoLog2025-10-31_Log.txt` 1432 B，內容「未讀」 | LC(b)：大小 1432 B；33 行，CR 33／LF 33（CRLF）；首行（最晚）`13:37:18_restartNox_Retry closing Nox.exe (3/3)`、末行（最早）`12:33:38_RebootCheck_NoHomeIconRestart`；標籤計數 restartNox 16、RebootCheck_CheckStart 8、RebootCheck_NoHomeIconRestart 3、CapturePic 2、close_all_explorer_windows 2、wait_click 1、clickAnkulua 1，合計 33＝行數，「其他」0 行 | **fix**：「未讀」已可由 live 補上實際內容，原文行保留 |
| C3 | 第 13 行 `0AutoLogGirlsFrontline_Oct_31.txt` 74 B，兩行 `21:04:50_GirlsFrontline: 497 min _Reboot`／`12:47:14_RebootCheck not exist` | LC(c)：74 B、2 行、CR 2；cat -A 兩行與原文逐字相同 | **accept**：原文成立 |
| C4 | 第 15 行前段 檔名是 `0AutoLog` 直接接檔名、少一個 `/` | LC(a)：兩檔檔名確為 `0AutoLog`＋`2025-10-31_Log.txt`／`GirlsFrontline_Oct_31.txt`；LC(e)：`common.py:41` `LogPath = os.path.join(BasePath,"Ankulua","0AutoLog")` 末端無分隔符，`RebootV4.py:49` `FileCheck=str(common.LogPath)+(Target_<月>_<日>.txt)` 為字串直接串接；另有 `module.py:75`、`sample.py:49`、`RebootGun.py:7`、多個 `_archived` 檔為 `str(Path/LogPath)+str(day)+"_Log.txt"` 樣式（LC(e) 補充 grep）；LC(h) 推演串接結果與 74 B 檔名吻合 | **fix**：補充檔名與現行／封存原始碼串接寫法的對照；僅寫吻合與位置，不寫「確定是它寫的」 |
| C5 | 第 15 行中段 現行 `GeneralFunction.lua` 的 `LogPath = rootPath.."0AutoLog/"` 帶斜線 | LC(d)：`LogPath = rootPath .. "0AutoLog/"` 的定義行在 `Auto1.lua:7`、`Auto2.lua:7`、`Maintain.lua:7`；`GeneralFunction.lua` 沒有該賦值，只有第 158、170、171、182、220、266、278、320、324、334、338 行使用 `LogPath`；第 158 行 `LogPath..LogName..os.date("_%b_%d")..".txt"`；Lua 的 `LogPath` 帶尾斜線 | **fix**：定義位置更正為「各 Auto／Maintain 腳本第 7 行」，原文行保留 |
| C6 | 第 15 行中段 2025-10-31 之後根目錄沒有再出現同型檔案 | LC(a)：根目錄非目錄項符合 `0AutoLog*` 的只有這兩個（目前無新檔）；LC(h)：`RebootV4.py:46` 定義 `RankCheck`，`RebootV4.py:285` 的呼叫被註解；`RebootGun.py:123` 的 `RankCheck(30,"GunNox")` 未註解，但其 `LogPath`（`RebootGun.py:6`）指向 `<USER-HOME>\Nox_share\Other\Dropbox\game\Transformer\\`（帶尾分隔符），與 `Ankulua` 根目錄無關 | **fix**：補充現況與呼叫端註解狀態（僅事實，不推論為何之後無新檔） |
| C7 | 第 15 行後段 內容與「Reboot」有關，可能對應 RebootV4／Nox 重啟的歷史紀錄 | LC(b)(c)(h)(h2)：兩檔分屬兩種寫法與命名；1432 B 檔的 `<label>_<message>` 格式與 `common.savelog`（`common.py:113` 起，組字 `time_item_message`、插入檔首）吻合；標籤中 `restartNox`（`Ankulua.py:83/86/92`）、`RebootCheck`＋`CheckStart`（`RebootV4.py:249`）、`RebootCheck`＋`NoHomeIconRestart`（`RebootV4.py:244`）、`clickAnkulua`（`RebootV4.py:82`、`Ankulua.py:70`）、`close_all_explorer_windows`（`RebootV4.py:187`、`Ankulua.py:48/49`）在現行 S 找得到；`wait_click`＋`Fail_<pic>` 只在 `RebootGun.py:79`（現行 `RebootV4.py`／`common.py`／`Ankulua.py` 未找到）；`CapturePic`＋`CapturePic Error` 作為 label／message 只在 `RebootGun.py:19`（現行寫成 `Exception`）；`Started Dropbox.`／`Dropbox.exe terminated.` 現行 S 未找到（`RebootV4.sikuli/CHANGELOG.md` 2026-07-31 記載已移除）；74 B 檔格式與 `RankCheck`（`RebootV4.py:61,71`）吻合 | **fix**：補充兩檔命名與行格式、標籤對應與「現行 S 未找到」清單；「可能對應」由吻合支持，2025-10-31 當時版本與執行者未知，不寫成確定 |
| C8 | 第 17 行 影響：無（只是殘留檔） | LC(f)：`push-log.ps1`（第 3–5 行）、`game-log-query.ps1`（第 54 行）、`game-scheduler.ps1`（兩份 sha256 相同；第 58、146、397 行）只讀 `0AutoLog`；LC(g)：STATE.md 第 98 行僅列此 item；其餘讀取者未稽核；潛在寫入點 `RebootV4.py:49`（呼叫被註解，見 C6） | **fix**：補充限制——只核了三支已知工具不讀根目錄，其餘讀取者未稽核 |
| C9 | 第 19 行 disposition：open（建議 accept，除非使用者要清理） | 屬 2026-10-01 的處置建議；本次不改 disposition 內容，追加段明寫「以本追加段為準」 | **accept**：原文行保留 |
| C10 | 第 23 行 待使用者決定：刪除、移入 `0AutoLog\` 或維持原狀？ | 屬使用者待決事項；本次不替使用者決定 | **accept**：原文保留，沿用原選項 |

列數 ＝ 10；C1–C10 各出現一次；disposition 與 J1'' 完全一致（fix＝C2、C4、C5、C6、C7、C8；accept＝C1、C3、C9、C10；defer＝無）。

## 範圍外發現（不改任何檔）

- **F-OOS-1**：LC(e) 顯示 `Ankulua.py:29`、`Bahamut.py:29`、`RebootV4.py:36` 為 `str(common.LogPath)+"Detail\\"+…`（自帶分隔符）；與本 item 無關，只記錄。
