# O2(d) 路徑 token 集合核對（2026-10-14）

方法（腳本 `paths2.pl`，與上一案相同）：對新增區段（CHANGELOG.md 第 3–9 行，共 7 行）每一行，用契約 regex 抽 token：磁碟機路徑 `[A-Z]:[\\][^ "`)]*`，以及以兩個反斜線開頭的 `<NAS-SMB>\` UNC 路徑。判定：(i) token 原樣是 `evidence/O1_sources.txt` 的子字串；(ii) 否則去尾端反斜線後是子字串；兩者皆否為 MISS。原始輸出不修剪，每個命中一列。

欄位：行號（新增區段內的相對行號，第 1 行＝CHANGELOG 第 3 行）⇥ 判定 ⇥ token ⇥ 判定依據

```
L2	IN-SOURCES	<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L2	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L2	IN-SOURCES	<DROPBOX-REAL-ROOT>\Game	原樣為 O1_sources.txt 子字串
L2	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game	原樣為 O1_sources.txt 子字串
L2	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L2	IN-SOURCES	<WORK-SCRIPT>\dropbox-game-bridge	原樣為 O1_sources.txt 子字串
L2	IN-SOURCES	<DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
L4	IN-SOURCES	D:\DropboxRealSync	原樣為 O1_sources.txt 子字串
L6	IN-SOURCES	D:\DropboxRealSync	原樣為 O1_sources.txt 子字串
L6	IN-SOURCES	<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog	原樣為 O1_sources.txt 子字串
TOTAL	10	MISS	0
```

新增區段內所有路徑皆以反引號包住（O2(d) 要求），token 以反引號結束，沒有吞進後面的中文字。
