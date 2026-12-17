# JComicDownloader 修復 manhuaren.com 支援（2026-11）

## 結論
- 原版 JComicDownloader（abc9070410/JComicDownloader）不支援 manhuaren.com（DM5 行動版同家族站），新增模組 `ParseManhuaren` 後可用。
- 工作副本：`C:\ClaudeCode\work-script\JComicDownloader\`（亦可由 `workflow-backup\work-script\JComicDownloader\` 看到）。
- 產出 jar：`target\JComicDownloader-v5.30.jar`；測試/下載目錄：`C:\ClaudeCode\work-script\JComicDownloader-test\`（內含 `down\`、`set.ini`、各次 log，屬殘留，未經允許不要刪）。

## 修改內容
| 檔案 | 改動 |
|---|---|
| `src/main/java/jcomicdownloader/module/ParseManhuaren.java` | 新增。解析系列頁/章節頁、解開 Dean Edwards packed script 取得圖片 URL、自有 `downloadImage` |
| `enums/Site.java`、`enums/EnumGenerator.java` | `parserModules` 陣列在 `ParseDM5` 後加入 `jcomicdownloader.module.ParseManhuaren` |
| `pom.xml` | repository URL 改 https；jaudiotagger 2.2.5 |

## 站點事實（manhuaren.com 與 m.dm5.com 是同一份資料）
- 必須行動版 UA（iPhone Safari）+ `Referer: https://www.manhuaren.com/`。
- 系列頁 `/manhua-<slug>/`，章節頁 `/m<cid>/`。章節列表：`<a href="/m208255/" title="..." class="chapteritem">第710话</a>`；名稱可為 话/卷/外传。
- 圖片 URL 內嵌在章節頁的 packed script；URL 帶簽章（`cid,key,uk,hkey,t`），CDN `*.cdndm5.com`，沒有 Referer 回 403。
- 付費章節沒有 script（抓不到）。
- m.dm5.com 與 manhuaren 清單完全相同（海賊王各 1007 筆、缺同樣 5 話），**不是獨立來源**。

## 踩雷（重要）
1. **unpack regex StackOverflow**：packed payload 很大，Java regex 要用 possessive quantifier。
2. **圖片 403**：內建 `Common.simpleDownloadFile` 用固定 Windows Chrome 41 UA、不帶 Referer → 403。模組改用自己的 `downloadImage`（行動 UA + Referer、3 次重試、檔名 `%03d.<ext>`）。
3. **URL 編碼**：路徑含中文（`港漫/风云全集/掃瞄0001.jpg`）、空格、`[` `]` `(` `)`（`海贼王[one_piece]/…/one piece(海贼王)_第525话_0001.png`）。必須逐 byte percent-encode（保留 `/ ? & = : % #` 與 unreserved），否則 403/400。只編非 ASCII 時，海賊王 21 話（467、468、470–478、487、507、508、511、514、517、520、522、523、525）會 HTTP 400；改成「不在白名單的 byte 全編」後修復。
4. 章節名尾端空白會造成資料夾名對不上 → `setParameters` 加 `.trim()`。
5. 若輸出目錄已有同名 zip，下載器會說「已經存在! 沒有下載失敗」直接略過，用目錄 `LastWriteTime` 偵測新資料夾時會漏。

## 建置
```powershell
$env:JAVA_HOME='C:\Program Files\Eclipse Adoptium\jdk-8.0.504.1-hotspot'
& 'C:\ClaudeCode\work-script\tools\apache-maven-3.9.9\bin\mvn.cmd' -q -o '-Dfile.encoding=UTF-8' -DskipTests package
```

## Console 執行（無 GUI）
`EnumGenerator.addSiteEnums()` 只有 `ComicDownGUI` 會呼叫，所以需要啟動器 `Cli.java`：
```java
EnumGenerator.addSiteEnums(); new SetUp().readSetFile(); ComicDown.main(a);
```
從 `JComicDownloader-test` 執行：
`java '-Dfile.encoding=UTF-8' -cp "JComicDownloader-v5.30.jar;<Cli所在資料夾>" Cli <章節或系列URL>`
下載位置 = `set.ini` downloadDirectory + 作品名 + 章節名。

## PowerShell 5.1 注意
- `-Dfile.encoding=UTF-8` 要加引號。
- 含中文的 .ps1 要存 UTF-8 **with BOM**。
- 檔名含 `[` 用 `-LiteralPath`。
- 長指令含括號/`$()` 易 parse 失敗，改寫腳本檔。
- `Start-Process -WindowStyle Hidden` 會靜默失敗，用 run_in_background。

## 已補齊的成果
| 作品 | 結果 | 位置 |
|---|---|---|
| 火影忍者 | 72/72 卷齊全、連號、每個 zip 皆可開啟且只含圖片（外傳與 700+ 話未下載，使用者未要求） | `Z:\Books\comic\岸本齊史-火影忍者(zip)` |
| 風雲 | 549–675 共 127 話補齊（zip）；115–121 話站上沒有 | `Z:\Books\comic\風雲(iso+rar)\510~` |
| 海賊王單話 | 368–1197 話，新資料夾每話一個 zip；站上缺 741、1120、1150、1176、1181 | `Z:\Books\comic\One Piece(jpg+png)\單話\海賊王NNNN.zip` |

- 海賊王 1–367 話站上只有卷（1–89 卷），使用者選擇不補。
- 風雲 `風雲-天下畫冊(mobi)`（98 檔）未驗證。
