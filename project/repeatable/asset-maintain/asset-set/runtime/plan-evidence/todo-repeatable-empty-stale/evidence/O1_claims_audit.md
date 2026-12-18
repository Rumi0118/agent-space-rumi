# O1 逐行主張核對（2026-10-14，commit 459580a 之後、尚未寫回 TODO.md）

快照：`evidence/TODO.before.md`（TODO.md 第 677–682 行，6 行、617 bytes）。快照完整性見 `O1_title_check.txt`（TITLE_OK）與 `O1_snapshot_hash.txt`（(i)(ii)(iii) 三組相等、CR=0；(v) 的三檔 sha256 與 `O1_status_before.txt`（128 行）已存）。

判定規則：該主張所描述的狀況或待確認問題在現況中「已不存在或已有明確結論」才算已解決，且須貼現況原文與行號。

## 現況事實（本次重新執行命令取得，不採信起草時的自述）

(a) `find project/repeatable -mindepth 1 -maxdepth 1 -type d`：6 個領域 —— asset-maintain、entertainment、finance、game-automation、home-assistant、home-life。
`find project/repeatable -mindepth 2 -maxdepth 2 -type d`：21 個主題，各主題 `find <主題> -type f | wc -l`：
asset-maintain/asset-set 6、asset-maintain/backup-maintain 6、asset-maintain/claude-fail-count 11、entertainment/free-game 6、entertainment/spotify 6、finance/creditcard-statement-sync 6、finance/stock-query-tool 6、finance/tw-stock-holdings 6、game-automation/ankulua-gf 135、game-automation/game-scheduler 19、game-automation/gf2 71、game-automation/nikke 70、game-automation/pokecard 102、game-automation/sikulix-maintain-method 10、home-assistant/audio-system 11、home-assistant/home-assistant-maintain 6、home-assistant/home-devices 6、home-life/balcony-plants 20、home-life/balcony-water-system 29、home-life/fishtank 27、home-life/fitness 6。
檔案數為 0 的主題：無（21 個全部 ≥6）。

(b) `ls project`：`one-shot`、`repeatable`（僅兩個）。`ls -d project/longterm project/onetime`：兩者皆 `No such file or directory`。
`TAXONOMY.rules.json:28`：`"allowed": ["one-shot", "repeatable"],`（R6，第 25 行 `"id": "R6"`，第 26 行 description 寫「split into exactly two buckets (merged from three on 2026-09-08: longterm/ folded into repeatable/)」）。

(c) `TAXONOMY.md:18`：`project/repeatable/<domain>/<topic>/` —「**持續存在或反覆執行的項目**（含原本區分的「長期」與「可重複」兩種語意，2026-09-08 合併）——沒有結束日，或同一套動作會反覆跑；…」。`TAXONOMY.md:17`：`project/one-shot/<YYYYMMDD-name>/` —「**一次性專案**——做完就結束…」。

(d) 結論出處：`TAXONOMY.md:17-18` 兩桶表格；`TAXONOMY.rules.json:25-29`（R6）、`:46-48`（R9，`"pattern": "project/repeatable/*/*/"`，description 起首「project/repeatable/ is domain/topic nested」）；`plans/project-bucket-restructure/project-bucket-restructure.md`：第 8 行「領域分類（使用者 2026-09-08 已確認）：」、第 3–5 行起因段「（one-shot／repeatable 兩桶；repeatable 底下是領域／主題兩層，…）」、第 57 行 objective「把 `project/onetime/` 改名為 `project/one-shot/`；把 `project/longterm/` 的 12 個專案與 `project/repeatable/creditcard-statement-sync` 依已確認的領域分類，重組為 `project/repeatable/<domain>/<topic>/` 兩層結構；…」、第 193 行 Checkpoint C 結果「TAXONOMY.md：…表格已改為 `one-shot`／`repeatable` 兩桶說明，…」。注意：該計畫記載使用者確認的是**領域分類**（第 8 行），兩桶是計畫的目標與其執行結果，不是使用者確認事項，本審核不宣稱使用者確認了兩桶。
結論：保留 `repeatable`，與 `one-shot` 共兩桶；原「長期」併入 `repeatable`。

## 逐行核對表

| 行號 | 內容性質 | 逐字引用（子句） | 判定 | 對照來源與行號 |
|---|---|---|---|---|
| 1（677） | 標題（同時帶主張 (a)） | 「project 的 repeatable 分類目前沒有成員」 | 已解決 | (a)：21 個主題、全 ≥6 檔 |
| 2（678） | Notes 標頭 | 「Notes:」 | 非主張 | — |
| 3（679）-1 | 歷史事件陳述 | 「2026-08-27 建立 project 三分類後」 | 已解決（被取代） | `git log` 丙：`ea7438b 2026-08-27` 建立三個桶；三分類結構已由 88a313b（拿掉 longterm/onetime）與 ad1364e（TAXONOMY 兩桶）取代；(b) 現況只有兩桶 |
| 3（679）-2 | 事實主張 | 「12 份內容全部落在 longterm（9）與 onetime（3）」 | 已解決（被取代） | (b)：`project/longterm`、`project/onetime` 不存在；`O1_basis_bing_longterm_topics.txt`：88a313b 把 12 個 longterm 主題搬進 `repeatable/<domain>/<topic>`（逐一列出） |
| 3（679）-3 | 事實主張 | 「repeatable 是空的」 | 已解決 | (a)：6 領域、21 主題、無 0 檔主題；最早進駐 repeatable 的 commit 為 2a24af6（甲） |
| 4（680）-1 | 歷史定義陳述 | 「當初的定義是「同一套動作會反覆跑，記的是做法與狀態」」 | 已解決（被取代） | (c)：`TAXONOMY.md:18` 現行定義已含「長期」語意並合併；ad1364e 的 TAXONOMY diff 刪除舊「可重複執行的小項目」列（`O1_basis_yi_ad1364e_TAXONOMY.diff`） |
| 4（680）-2 | 事實主張 | 「這 12 份沒有一份符合，我沒有硬塞」 | 已解決 | (c) 現行定義含「持續存在…沒有結束日」；88a313b 已將 longterm 的 12 個主題併入 repeatable（見上列），repeatable 因此有成員 |
| 5（681）-1 | 待確認問題 | 「這個分類是否真的需要存在，還是三分法其實兩格就夠」 | 已解決（已有明確結論） | (d)：兩桶，保留 repeatable；`TAXONOMY.rules.json:28`、`TAXONOMY.md:17-18`、plan 第 57／193 行 |
| 5（681）-2 | 選項（非主張） | 「若要保留，可以想想有哪些既有內容其實屬於它（例如反覆執行的維護流程、定期盤點作業），或它本來就是為未來預留」 | 非主張（選項）；現況對照 | (a) 現況已落地的主題清單；例如 `asset-maintain/backup-maintain`（維護類）等 21 個主題 |
| 6（682） | 空白行 | （空） | 非主張 | — |

快照行數：6　列數：10（≥ 快照行數，第 3、4、5 行各拆子列）
checked：lines=6，sources=4（(1) project/ 現況目錄與各主題檔案數；(2) TAXONOMY.md + TAXONOMY.rules.json；(3) git 歷史完成依據 commit（2a24af6、88a313b、ad1364e，見 `O1_commit_basis.md`）；(4) plans/project-bucket-restructure/project-bucket-restructure.md）。

## 閘門判定（O1 verification (3)）

「仍成立」：0 項；「無法判定」：0 項；其餘事實主張與待確認問題全部「已解決」。→ 建立 finding：

- **F-1**：此待辦（TODO.md 第 677 行）已過時。disposition ＝ **fix**。驅動 O2，N＝1。
