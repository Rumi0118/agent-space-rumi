# 證據封存 — 2026-10-03 team 11 隊長又空（00:46~00:55，第 3 次同型事件）

**封存時間**：2026-10-03 ~01:00　**來源**：`D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\`（`cp -p`，內容未改）
**事件**：00:13 換隊失敗鏈 → 00:46:41 `GFMissionTeamInStartfail_0046` → GFTitle 循環 → 使用者回報「11 隊隊長剛剛又空了，我剛剛把它加回去」→ 00:55:37 `BackToTitle, Use Time: 8min 42sec`（GFTitle 第 24 輪跳出，**0 次 ExitGame**）。

| 檔案 | 已看？ | 內容（事實） |
|---|---|---|
| `0016_GFChange3Fail.png` | 是 | 「梯隊編成」頁，換隊中途：一隊只剩第 1 格 **Zas M21（突擊步槍，LV100）**，其餘 4 格為空（選擇角色）；左側梯隊列表顯示 2~9，底部「10」被截到，**當下選取的是哪一隊看不出來** |
| `0046_GFMissionTeamInStartfail_dollinfo.png` | 是 | **不是**隊長彈窗；畫面是人形「劊子手-血魔獵狂」詳細資料頁（NO.175，返回鈕在左側）。即 `GFMissionTeamIn` 失敗當下，畫面停在某人形的詳細資料頁 |
| `GirlsFrontline_Oct_03_main_snapshot-0956.txt` | — | 10-03 主 log（截至約 00:56；新→舊） |
| `detail_Oct03_0010-0956_changefail-to-recovery.txt` | — | Detail 節錄 00:10~00:56（換隊失敗鏈→脫困） |

**這次沒有抓到彈窗文字**：缺隊長彈窗是否出現、顯示第幾隊，無直接畫面證據（腳本的失敗快照停在人形資料頁）；「team 11 缺隊長」為**使用者回報**。

> **更正（2026-10-04 晚）**：`0016_GFChange3Fail.png` 的「一隊只剩 Zas M21、其餘 4 格空」是**預期結果**（使用者說明），不是失敗證據；`GFChange3Fail` 快照只表示「選中的隊有空格→進 `GFChangeReset()`」。
