# O2(b)(c) 窮舉 grep 與逐筆判定（修改後 README.md，去 \r）

指令：`grep -nE 'DropboxRealSync|RealSync|實際同步|分鐘|PT10M|IntervalMinutes' README.md`（共 10 筆；`實際同步`、`PT10M` 在 README 內 0 筆）。

| 新檔行 | 命中 | 判定 | 對照 |
|---:|---|---|---|
| 23 | push-log 區塊內註解「現為每 10 分鐘，2 分鐘時頻繁上傳…」 | 保留：與磁碟檔逐字相同（區塊 diff 為空，見 O2_block_diff.txt）；「每 10 分鐘」＝XML `PT10M` | O1_sources.txt Push XML `<Interval>PT10M</Interval>` |
| 36 | F-06 新增說明「現為每 10 分鐘」 | 通過 (c)：頻率＝`PT10M` | 兩份 XML 皆 `PT10M` |
| 38 | F-07「指向 `D:\DropboxRealSync` 的舊鏡像段」 | 保留：刻意的歷史敘述，標明為已移除的舊路徑（同行含 `v1.3.0`），與 wiki:113「舊路徑 `D:\DropboxRealSync`…從未實際同步」一致；不是現行路徑宣稱。QA 執行後審核（D1）後，同行後半句的現行目的端由縮寫 `R:\CloudData\...` 改成完整路徑 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，此行 grep 命中與判定不變 | wiki:113 |
| 81 | `[int]$IntervalMinutes` | 保留：register-tasks 區塊逐字 | register-tasks.ps1 |
| 90 | `$IntervalMinutes` | 同上 | 同上 |
| 96 | Description 字串含 `$IntervalMinutes` | 同上 | 同上 |
| 99 | `-IntervalMinutes 10`（Push） | 同上；與 XML `PT10M` 一致 | Push XML |
| 100 | `-IntervalMinutes 10`（Pull） | 同上；與 XML `PT10M` 一致 | Pull XML |
| 104 | 「Pull 排程刻意延後 1 分鐘啟動」 | 保留且相符：Pull StartBoundary 17:56:12 比 Push 17:55:11 晚約 1 分鐘；register-tasks `-StartDelayMinutes 1` | 兩份 XML |
| 131 | F-13 新行「皆每 10 分鐘」 | 通過 (c)：Push、Pull 皆 `PT10M` | 兩份 XML |

結論：README 內所有頻率敘述（L23、L36、L99–100、L131）皆與 XML `PT10M` 一致；現行路徑敘述已無 `D:\DropboxRealSync`（僅 L38 為標明「已移除舊路徑」的歷史說明）；無「每 2 分鐘」宣稱殘留（L23 的「2 分鐘時…」是腳本註解對過去頻率的描述，與磁碟檔相同，保留）。
