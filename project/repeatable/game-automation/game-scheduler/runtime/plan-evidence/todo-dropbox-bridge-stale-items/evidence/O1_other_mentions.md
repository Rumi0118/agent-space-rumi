# O1(6) 全檔掃描（2026-10-14）

命令：`grep -n -i -E 'dropbox|GameLogBridge|push-log|pull-scripts|CloudData' TODO.md`（改前 `TODO.md`，`grep -c` 實測 14 個命中行）。

| 行 | 歸屬 | 說明 |
|---:|---|---|
| 32 | 其他→無關 | GF2 的 bat 指令，路徑 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\…`（遊戲 `runsikulix` 的舊路徑），與 dropbox-game-bridge 無關 |
| 33 | 其他→無關 | 同上，`runsikulix.cmd -r ..\GF2.sikuli` |
| 42 | 其他→無關 | 已完成（`- [x]`）的 game-automation-ops SKILL 項目，Notes 提及 `Dropbox Smart Sync 路徑短名問題`，與橋接腳本無關 |
| 133 | 其他→無關 | Nikke CapturePic 錯誤項目，Notes 內的畸形字串範例 `042215_D:\Dropbox\Imag.png`，與橋接腳本無關 |
| 242 | 第 242 行 Human 項目 | `手動刪除 D:\DropboxRealSync`（標題） |
| 244 | 第 242 行 Human 項目 | 該項目的 Notes（`Dropbox Smart Sync 佔位檔資料夾…`） |
| 247 | 第 247–253 行區塊 | README 項目標題 |
| 249 | 第 247–253 行區塊 | 主張（功能段） |
| 250 | 第 247–253 行區塊 | 主張（pull-scripts 區塊） |
| 251 | 第 247–253 行區塊 | 主張（使用方法／使用限制） |
| 253 | 第 247–253 行區塊 | 路徑行 |
| 255 | 第 255–259 行區塊 | CHANGELOG 項目標題 |
| 257 | 第 255–259 行區塊 | 主張（v1.3.0 項目） |
| 259 | 第 255–259 行區塊 | 路徑行 |

合計：其他 4（32、33、42、133，皆無關）＋第 242 行 Human 項目 2（242、244）＋README 區塊 5（247、249、250、251、253）＋CHANGELOG 區塊 3（255、257、259）＝14。

第 242 行 Human 項目與第 244 行不在本案範圍，位元組不動。
