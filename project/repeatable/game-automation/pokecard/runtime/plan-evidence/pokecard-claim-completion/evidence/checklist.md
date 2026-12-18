# checklist.md -- C6（commands/sikulix-maintain-checklist.md 群組 1、2、3、4、5、8；E2 初版，E5 定稿）

記錄時間：2026-11-01（E5 定稿 03:46）。依據：`commands/sikulix-maintain-checklist.md`（逐組讀過）。

## 0. 本次「改動」彙總
- 對既有 .py 的改動：**0 項**。PokeCard.py sha256 前後皆 `A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376`；`fc /b` 對 `evidence\baseline\PokeCard.py` 與 live 檔「no differences encountered」（diff＝0）。PokeCardTest.py（`4845FD77…`）、PokeCardProbe.py（`68AFD751…`）、`libs\common.py`（`FD26317E…`）同為 baseline 值（`o7\sha256_after.txt`）。
- 新增檔 1 個：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbeMail.sikuli\PokeCardProbeMail.py`，最終 sha256 `E8F87C3FF18CD20501490326022284478048E336999764B9FCA4A0727EA243D8`（394 行、17 個 def）。歷史 sha：第一次 E2 run `08095D84…`；第二次 E2 run `C3650A53…`；加 gift 階段後 `451FD21C…`；加 settle 階段後（最終）`E8F87C3F…`。檔內 `PHASES` 最終值為 `["settle"]`（L23；唯讀階段）。
- 新增檔使用方式（harness）：以 `cmd /c ".\runsikulix.cmd -r ..\PokeCardProbeMail.sikuli"`（工作目錄 `…\Sikulix-new\SKL`）執行，`PHASES` 可為 `mail`／`task`／`settle`／`gift`；執行時取得／釋放 `RemoteRun_lock.txt`（C5）。O4a 的 handler 實跑使用既有 `PokeCardTest.sikuli`（harness，未修改）→ `handle_daily_reward` → `daily_reward_v2`。
- PokeCard.py 的 def 數前後相同：69（baseline `evidence\baseline\PokeCard.py`，1617 行）＝69（live，1617 行）。

## 1. 「改動前」（PokeCard.py baseline）一次
改動前＝E0 開始時 PokeCard.py 為 baseline（`evidence/baseline/PokeCard.py`）。六組在此狀態下的適用性：
- 群組 1：PokeCard.py 目前沒有本 Contract 的註解；已存在的 `daily_reward_v2` 註解（PokeCard.py:1038）指向 `items/todo-daily-reward-rerun-20261031`，是一行指標。
- 群組 2：mail 路徑 FLOW（PokeCard.py:1195–1206）兩個步驟都已有獨立 `"check"`（1198、1203）。
- 群組 3：mail 路徑現有等待值 `wait(5)`（1175）、`sec=10, delay=3`（1190）。
- 群組 4：1198、1203 為 FLOW check 的零等待探測；1188 `region.exists(X, 0)` 在 `_claim_all_mail` 內，屬 O2 稽核範圍（見 `exits.txt`）。
- 群組 5：O1 episodes（`episodes.csv` 19 列）／O2 exits（`exits.txt` 58 條）的 finding 各自獨立列。
- 群組 8：mail 路徑 2 個 step、daily_reward 2 個 step。

## 2. 「改動後」六組逐組（針對本次實際改動：PokeCard.py diff＝0；新增 Probe 腳本；harness 使用）

### 群組 1　Contract 修復的程式碼註解紀律 — 結論：符合（PokeCard.py 無改動，沒有新註解需求）；Probe 腳本部分超出字面「一行」，已註明
- 具體內容：PokeCard.py diff＝0，因此沒有新增任何註解、沒有新增 PROJECT.md「Contract 修復索引」列（沒有修復可索引）。
- Probe 腳本 `PokeCardProbeMail.py` L2 為單行指標 `# plans/pokecard-claim-completion（2026-11-01）：O3 信箱診斷探針（獨立腳本，不改 PokeCard.py）`；L3–L4 為「做什麼／不做什麼」操作邊界說明（超過「只留一行」的字面要求；不含推導、時間戳、margin 計算；保留，QA 若要求字面一行，刪 L3–L4 無功能影響）。L23 註解標明 `PHASES` 可選值與「唯讀」範圍。
- 處置紀錄（原因與證據）放在 `evidence\` 與 items（O8），不放進 PokeCard.py。

### 群組 2　detect_stage() check-fallback — 結論：不適用（有 Grep 證據）
- 具體內容：PokeCard.py diff＝0，FLOW 未動。Probe 腳本 Grep `run_flow|"check"` → 0 命中（E5 重跑；全檔 394 行）；不定義 FLOW、不呼叫 `common.run_flow`。因此沒有「只有 action 沒有 check」的步驟。

### 群組 3　優先修精準度而非延長 timeout — 結論：符合（沒有用延長等待當修法；沒有改任何既有等待值）
- 具體內容：PokeCard.py diff＝0，`wait(5)`（1175）、`sec=10, delay=3`（1190）、`SECONDARY_TIMEOUT` 都沒動。
- Probe 腳本的等待值全是「量測上限」而非修法：L121 `region.exists(ANCHOR, 10)`（點 X 回大廳驗證）、L246／L293 `region.exists(XBTN, 25)`（沿用 PokeCard.py:1100 `daily_reward_v2._open_reward_track_panel` 同一個 25 秒）、L325 `region.exists("1780569123868.png", 25)`（商店兌換處面板量測；實測 22.8／23.8 s 出現，記錄為事實，見 `o6\o6_record.md` §2.1）、settle 階段 L298–L301 固定 `time.sleep(wait_s)`＝25 s／15 s／15 s（overview0／daily／overview1；非條件等待，是本探針為了取得分頁畫面而設的固定間隔，不是任何修法，也沒有搬進 PokeCard.py）。
- L83 `region.exists(Pattern(pic).similar(sim), 0)`：量測用分數探測，不是降低門檻去讓點擊成功；點擊（L119、L153、L244、L291、L323）全用 PokeCard.py 現有預設門檻的 `common.pic_click`。

### 群組 4　預期出現用 method="find"、不確定用裸 exists — 結論：符合（附 region= 保留核對）
- 具體內容：PokeCard.py diff＝0。Probe 腳本全檔 `common.pic_click(` 共 5 處（L119、L153、L244、L291、L323），皆帶 `region=region`；`region.exists(` 全為 `region.` 前綴（L83、104、105、110、118、121、165、167、246、247、293、322、325），沒有裸全螢幕 `exists(`。
- L165、L167（面板輪詢）是「等它出現」的輪詢，找不到是輪詢過程的正常一部分，維持裸 exists（判斷準則 2）；逾時有明確失敗出口並截圖（`nopanel`／`abort`＝`panel_not_seen_30s`）。

### 群組 5　多症狀分開記錄 — 結論：符合
- 具體內容：O1 的 17 個 finding、O2 的 38 個 finding、O3 的 F1–F7 各自獨立列於 `dispositions.md`，每列一個 disposition＋下一步診斷；O4a 的 F-O4-1…9 於 `o4\finding_map.md` 逐條獨立列；原 item `todo-daily-reward-rerun-20261031.md` 的兩個症狀（任務面板開啟慢；逐分頁完成判定）拆成兩個獨立 item 並互相連結（O8b）。沒有把不同症狀合併成單一因果敘述；因果詞掃描見 `causal_words.txt`。
- Probe 腳本只輸出事實：一次試驗一筆 `trials_raw.jsonl`、一次分頁截圖一筆 `settle_raw.jsonl`／`gift_raw.jsonl`；沒有因果欄位。

### 群組 8　簡化寫法 ≠ 減少 FLOW state — 結論：不適用（有 Grep 證據）
- 具體內容：PokeCard.py diff＝0，FLOW state 數量不變（mail 路徑 2 個 step（1195–1206）、daily_reward 2 個 step（1020–1031），與 baseline 相同）。Probe 腳本不改寫任何 FLOW、不合併任何 state（Grep `"check"` 0 命中）。

## 3. 完整性核對（E5）
- `compile()`（Blender Python 3.11.7，`-I`）：PokeCardProbeMail.py、PokeCard.py、PokeCardTest.py、PokeCardProbe.py、libs\common.py 皆 COMPILE_OK（`o7\compile_out.txt`；PokeCardProbe.py 帶 UTF-8 BOM，首次以 utf-8 解碼出現假失敗，改以 utf-8-sig 解碼後 OK，兩次輸出都留在檔內）。限制：這是 py3 語法檢查；PokeCard.py 實際執行環境是 SikuliX／Jython 2.7，py3 通過不等於 Jython 通過；Probe 腳本的 Jython 相容性以其實際 live run（E2 兩次、gift 一次、settle 一次）為準（皆跑完）。
- C9：`o7\manifest_after_recomputed.txt` 39 條 vs `manifest_before.txt` 39 條，`Compare-Object` 差異 0。
- IDE：E5 當下 `java`／`javaw` 行程 0 個、視窗標題含 Sikuli／PokeCard／.py 的行程 0 個（見 `o7\o7_record.md` §5）。
- O7 判定（QA 第二輪，2026-11-01）：GREEN。Contract O7（L180–187）只要求 fix finding 有 O4／O5／O6 outcome 明確承接，不要求該 outcome 為 GREEN；承載者為 O4a（RED）。fix 且 0 diff：以既有 v2 承接，「以 diff 為證」只剩承載者聲明。O4a RED，計畫不能宣告完成。（見 `o7\o7_record.md` §9、`unverified.md` U23）
