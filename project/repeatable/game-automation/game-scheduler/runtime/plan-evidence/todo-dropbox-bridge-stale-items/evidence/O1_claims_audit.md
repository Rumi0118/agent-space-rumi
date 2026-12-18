# O1 逐行主張核對（2026-10-14）

快照：`evidence/TODO.before.md`（`TODO.md` 第 247–260 行，`wc -l`＝14）。快照完整性見 `O1_snapshot_hash.txt`（(i)(ii)(iii) 全部相等，(iv) CR＝0，第一次取得即成立，無重取）。

事實來源（共 4 項）：
1. `work-script/dropbox-game-bridge/README.md` 現況（2026-10-14 19:3x 讀取，156 行）。
2. `work-script/dropbox-game-bridge/CHANGELOG.md` 現況（36 行）。
3. 資料夾頂層全部腳本檔，`find -maxdepth 1 -type f \( -name '*.ps1' -o -name '*.vbs' \)` 實測 **5 支**：`_run-hidden.vbs`、`pull-scripts.ps1`、`push-log.ps1`、`register-tasks.ps1`、`sync-both.ps1`。
4. git 歷史：`2db121a`、`756e092`、`15618ed`（見 `O1_commit_basis.md`）。

判定規則：該主張所描述的缺漏／錯誤在現況檔案中已不存在＝已解決（貼現況原文與行號）。CHANGELOG 缺漏以任一版本條目已記載為已解決。

| 行 | 性質 | 內容／主張（逐字） | 判定 | 對照現況（來源:行號與原文） |
|---:|---|---|---|---|
| 247 | 標題 | `- [ ] **[遊戲點擊][Claude] dropbox-game-bridge README.md 對齊現況** <haiku>` | — | 標題行，非事實主張 |
| 248 | Notes 標頭 | `Notes:` | — | — |
| 249 | 事實主張 | 「功能段（line 4-7）仍描述 DropboxRealSync 為目的地；」 | **已解決** | README 現況功能段在 line 4–7。line 4：「在「腳本運作資料夾」(`<DROPBOX-ROOT>\Game\`) 與「NAS Cloud Sync 同步資料夾」(`<NAS-DROPBOX-ROOT>\Game\`) 之間…」；line 6：「→ `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog` 鏡像（`/MIR`）」；line 7：「`<NAS-DROPBOX-ROOT>\Game`（排除 `Ankulua\0AutoLog`）→ 運作資料夾」。該區段不含 `DropboxRealSync`（`grep -n -i DropboxRealSync README.md` 全檔只命中 line 38，見下） |
| 250 | 事實主張 | 「pull-scripts 程式碼區塊（line 32-38）仍顯示舊 DropboxRealSync 路徑；」 | **已解決** | 現況 pull-scripts 區塊在 README line 41–51（行號已移動，以內容對應）：line 44 `$src = "<NAS-DROPBOX-ROOT>\Game"`；line 49 `/XD "<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog" \`` ；區塊內無 `DropboxRealSync` |
| 251 | 事實主張 A | 「使用方法（line 111）仍說「每 2 分鐘」；」 | **已解決** | 現況使用方法在 line 130–140；line 131：「**自動**：`GameLogBridge_Push` 與 `GameLogBridge_Pull` 皆每 10 分鐘，登入期間持續執行…」。該節無「每 2 分鐘」。README 全檔含「分鐘」的行（`grep -n '分鐘'`）：23、36、104、131（line 99–100 為 `-IntervalMinutes 10`）；其中含「2 分鐘」只有 line 23（`grep -n '2 分鐘'` 只命中 23；見下「歷史註記說明」） |
| 251 | 事實主張 B | 「使用限制（line 125）仍提 DropboxRealSync。」 | **已解決** | 現況使用限制在 line 142–147；該節 line 143–147 無 `DropboxRealSync`；line 145 為「`Keep` 子資料夾…會被 `/MIR` 鏡像到 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`」 |
| 252 | 事實主張 | 「腳本本體已正確，文件未同步。」 | **已解決** | (a)「腳本本體已正確」：對 5 支腳本逐支核對——`push-log.ps1` line 3 `$src = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog"`、line 4 `$dst = "<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog"`；`pull-scripts.ps1` line 3 `$src = "<NAS-DROPBOX-ROOT>\Game"`、line 4 `$dst = "<DROPBOX-ROOT>\Game"`、line 8 `/XD "<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog"`；`register-tasks.ps1` line 26–27 `-IntervalMinutes 10`（Push 0 分延遲、Pull 1 分延遲）；`sync-both.ps1`（5 行）只呼叫 push-log／pull-scripts，無路徑與間隔；`_run-hidden.vbs`（3 行）無路徑與間隔。5 支腳本 `DropboxRealSync` 命中數皆 0。**界線**：Push 間隔只核對 `register-tasks.ps1` 檔內宣告，未查 `schtasks` 實際排程狀態。(b)「文件未同步」是對 249–251 的總結，隨該三行皆已解決而解決 |
| 253 | 路徑 | `路徑：<WORK-SCRIPT>\dropbox-game-bridge\README.md` | — | 路徑行，非事實主張（該路徑為 junction，實際檔案即上列 README.md） |
| 254 | 空白 | （空白行） | — | — |
| 255 | 標題 | `- [ ] **[遊戲點擊][Claude] dropbox-game-bridge CHANGELOG.md 補 v1.3.0** <haiku>` | — | 標題行，非事實主張 |
| 256 | Notes 標頭 | `Notes:` | — | — |
| 257 | 事實主張 A | 「v1.3.0 項目（降頻 2→10 分鐘、…）未寫入。」之降頻 | **已解決** | CHANGELOG line 10 `## v1.3.0 — 2026-08-20`；line 11：「…並將 `GameLogBridge_Push` 排程頻率從每 **2 分鐘**降至每 **10 分鐘**。」（記在 v1.3.0） |
| 257 | 事實主張 B | 「…、$dst 改 R:\CloudData 路徑、…」未寫入 | **已解決** | CHANGELOG line 3 `## v1.3.1 — 2026-08-21`；line 4：「`push-log.ps1` 的 `$dst` 由 `<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog` 改為 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`」（記在 **v1.3.1**，依 Contract 判準任一版本條目即算） |
| 257 | 事實主張 C | 「…、DropboxRealSync 廢棄）未寫入。」 | **已解決** | CHANGELOG line 11：「移除 push-log.ps1 的 DropboxRealSync 鏡像段落（`D:\DropboxRealSync` 未連接任何 Dropbox 客戶端、長期無效執行）」（記在 v1.3.0）；line 6、8 亦有（v1.3.1） |
| 258 | 事實主張 | 「磁碟上最新條目仍是 v1.2.0（2026-07-31）。」 | **已解決** | `grep -n '^## v' CHANGELOG.md`：3:`## v1.3.1 — 2026-08-21`、10:`## v1.3.0 — 2026-08-20`、17:`## v1.2.0 — 2026-07-31`、24:`## v1.1.0`、31:`## v1.0.0`。第一個標題 v1.3.1 新於 v1.2.0 |
| 259 | 路徑 | `路徑：<WORK-SCRIPT>\dropbox-game-bridge\CHANGELOG.md` | — | 路徑行，非事實主張 |
| 260 | 空白 | （空白行） | — | — |

列數：14（等於快照 `wc -l`）。

## 歷史註記說明（README 現況仍含「2 分鐘」或 `DropboxRealSync` 的行）

`grep -n -i -E 'dropbox|分鐘|CloudData' README.md` 中含「2 分鐘」或 `DropboxRealSync` 的行只有兩行：
- line 23：`# 頻率由 Task Scheduler 控制（現為每 10 分鐘），2 分鐘時頻繁上傳會導致 NAS Cloud Sync auth 被撤銷`——說明「現為每 10 分鐘」，「2 分鐘」是解釋為何降頻的過去式理由，不是描述現行間隔，也不涉及目的地。
- line 38：`（v1.3.0 移除的是指向 `D:\DropboxRealSync` 的舊鏡像段——該目錄未連接任何 Dropbox 客戶端，每次執行為死程式碼；現行步驟 1 的 `/MIR` 目的端是 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，不是被移除的那一段。）`——明說該段已被移除，並指明現行目的端為 `R:\CloudData\…`，不是描述 DropboxRealSync 為目的地。
另 line 36 寫「現為每 10 分鐘」、line 104 的「1 分鐘」是 Pull 排程延後啟動，均與「2 分鐘」或 DropboxRealSync 無關。

## 閘門與 finding

- README 項目：事實主張 249、250、251A、251B、252 共 5 項皆「已解決」→ 無「仍成立」「無法判定」。
- CHANGELOG 項目：事實主張 257A、257B、257C、258 共 4 項皆「已解決」。

| id | 項目 | 內容 | disposition |
|---|---|---|---|
| F-1 | README 對齊現況（第 247 行） | 此待辦已過時：全部主張已在現況解決 | **fix** |
| F-2 | CHANGELOG 補 v1.3.0（第 255 行） | 此待辦已過時：全部主張已在現況解決（分記於 v1.3.0 與 v1.3.1） | **fix** |

N＝2。

checked: lines=14, sources=4（scripts 5 支）。
