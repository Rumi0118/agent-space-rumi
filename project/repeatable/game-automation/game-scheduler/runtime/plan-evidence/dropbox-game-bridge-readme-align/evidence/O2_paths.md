# O2(d) 路徑 token 集合核對（重做版，2026-10-14）

QA 執行後審核指出前一版有兩個問題：只列 14 個（未貼契約 regex 的原始輸出，被預先修剪），且 L38 的 `R:\CloudData\...` 不在 `O1_sources.txt` 內。重做內容：
1. README L38 的 `R:\CloudData\...` 改為完整路徑 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（只動 F-07 同一個 hunk，hunk 數仍為 18）。
2. 以下是契約 regex 的**原始輸出，不修剪**，每個命中一列（同一路徑出現在不同行，各算一列）。

方法（腳本 `paths2.pl`）：對 README 每一行，用契約 regex 抽 token：
- 磁碟機路徑 `[A-Z]:[\\][^ "`)]*`
- UNC 路徑：以兩個反斜線開頭的 `<NAS-SMB>\` 後接 `[^ "`)]*`

判定規則只有契約允許的兩條：(i) token 原樣是 `evidence/O1_sources.txt` 的子字串；(ii) 若 (i) 不成立，去尾端反斜線後是子字串；兩者皆否則 MISS。MISS 只能靠「明示歷史註記」放行；本次沒有 MISS，所以沒有任何放行。

特殊 token：
- L21 `<NAS-DROPBOX-ROOT>（NAS`：regex 遇到空白才停，所以被後面的全形括號內容連在一起。它是 push-log.ps1 區塊內的註解原文，逐字存在於 `O1_sources.txt`（原樣子字串），不是 README 自己的路徑宣稱。
- L38 `D:\DropboxRealSync`：同時是明示歷史註記（同行含 `v1.3.0`，句意「已移除的舊鏡像段」），也原樣出現在 `O1_sources.txt`（wiki:113 與腳本註解）。
- L4、L107 的尾端反斜線 token（`…\Game\`、`…\dropbox-game-bridge\`）：原樣即為 `O1_sources.txt` 子字串。
- L27 UNC `<NAS-SMB>\OldData\00`：regex 遇到空白停止，所以後面的 `Old Game Log\Record` 不在 token 內；token 原樣在 sources 內。

## 修改後（README.md，155 行）— 契約 regex 原始輸出

欄位：行號 ⇥ 判定 ⇥ token ⇥ 判定依據

```
L4	IN-SOURCES	<DROPBOX-ROOT>\Game\	原樣為 O1_sources.txt 子字串
L4	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\	原樣為 O1_sources.txt 子字串
L6	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L7	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game	原樣為 O1_sources.txt 子字串
L17	IN-SOURCES	<DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L18	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L19	IN-SOURCES	<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\push-log_run.log	原樣為 O1_sources.txt 子字串
L21	IN-SOURCES	<NAS-DROPBOX-ROOT>（NAS	原樣為 O1_sources.txt 子字串
L27	IN-SOURCES	<NAS-SMB>\OldData\00	原樣為 O1_sources.txt 子字串
L36	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L38	IN-SOURCES	D:\DropboxRealSync	原樣為 O1_sources.txt 子字串
L38	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L44	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game	原樣為 O1_sources.txt 子字串
L45	IN-SOURCES	<DROPBOX-ROOT>\Game	原樣為 O1_sources.txt 子字串
L46	IN-SOURCES	<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\pull-scripts_run.log	原樣為 O1_sources.txt 子字串
L49	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L58	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge	原樣為 O1_sources.txt 子字串
L77	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge	原樣為 O1_sources.txt 子字串
L107	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge\	原樣為 O1_sources.txt 子字串
L112	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge	原樣為 O1_sources.txt 子字串
L136	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1	原樣為 O1_sources.txt 子字串
L137	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts.ps1	原樣為 O1_sources.txt 子字串
L138	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge\sync-both.ps1	原樣為 O1_sources.txt 子字串
L145	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
TOTAL	24	MISS	0
```

## 修改前（README.before.md，135 行）— 同一支腳本、同一個 regex 的原始輸出（對照用）

```
L4	IN-SOURCES	<DROPBOX-ROOT>\Game\	原樣為 O1_sources.txt 子字串
L4	MISS	<DROPBOX-REAL-ROOT>\Game\	不在來源內
L15	IN-SOURCES	<DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L16	MISS	<WORK-SCRIPT>\dropbox-game-bridge\push-log_run.log	不在來源內
L18	IN-SOURCES	<NAS-SMB>\OldData\00	原樣為 O1_sources.txt 子字串
L32	MISS	<DROPBOX-REAL-ROOT>\Game	不在來源內
L33	IN-SOURCES	<DROPBOX-ROOT>\Game	原樣為 O1_sources.txt 子字串
L34	MISS	<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts_run.log	不在來源內
L36	MISS	<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog	不在來源內
L43	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge	原樣為 O1_sources.txt 子字串
L59	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge	原樣為 O1_sources.txt 子字串
L87	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge\	原樣為 O1_sources.txt 子字串
L92	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge	原樣為 O1_sources.txt 子字串
L116	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1	原樣為 O1_sources.txt 子字串
L117	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts.ps1	原樣為 O1_sources.txt 子字串
L118	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge\sync-both.ps1	原樣為 O1_sources.txt 子字串
TOTAL	16	MISS	5
```

## 結論

- 修改後共 24 個命中（16 個相異 token），MISS 為 0（末列 TOTAL 24 MISS 0）。
- 修改前 TOTAL 16 MISS 5；那些 MISS 即 F-01／02／03／05／08／14 修掉的舊路徑（`D:\DropboxRealSync\…`、`<WORK-SCRIPT>\dropbox-game-bridge\*_run.log`）。
- 修改後沒有任何 token 需要靠『歷史註記』放行；L38 的 `D:\DropboxRealSync` 同時符合兩條。
