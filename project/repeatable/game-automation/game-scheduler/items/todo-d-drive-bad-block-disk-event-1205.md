# D: 回報壞區塊（disk event 7）

**狀態**：待辦（open）　**發現**：2026-12-05（ankulua-gf 第32輪 log review，唯讀）

## 事實
- System log：`\Device\Harddisk1\DR1 有損壞區塊`，12-02 13:26:35／39／44、12-05 10:56:26（近 60 天僅這 4 筆）。
- Harddisk1＝TOSHIBA MK1652GSX（149 GB）＝D:；Nox（含 `nox-disk2.vmdk` 約 74 GB）與 Dropbox 遊戲腳本／log 都在 D:。
- `Get-PhysicalDisk` 回報 Healthy。壞區塊落在哪個檔案、SMART 數值：未查。
- 相關：ankulua-gf `items/todo-nox-process-gone-script-not-reloaded-1202.md`（時間巧合，未證實因果）。

## 構想
- 查 SMART（唯讀）；備份 D: 上的腳本與 Nox VM；之後考慮換碟。chkdsk /r 會長時間佔用磁碟、影響排程，需使用者同意與時段。
