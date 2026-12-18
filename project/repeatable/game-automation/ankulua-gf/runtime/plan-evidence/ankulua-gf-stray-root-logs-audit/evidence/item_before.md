# Ankulua 根目錄 2 個疑似路徑錯誤產生的舊 log 檔

**狀態**：待辦（open，低優先）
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
