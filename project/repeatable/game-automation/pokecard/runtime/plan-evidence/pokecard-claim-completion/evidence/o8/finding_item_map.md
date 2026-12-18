# finding_item_map.md（O8a：finding → item 對照；E5）

items 目錄：`<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\pokecard\items\`

簡稱：
- A＝`todo-mailreceive-claimallmail-confirm-not-found.md`（信箱）
- B＝`todo-dailyget-claim-gift-step3-fail-but-done-logged.md`（商店每日禮物 daily_get）
- C＝`todo-dailyreward-claimalltracks-repeated-fail.md`（舊 `_claim_all_reward_tracks` 重複失敗）
- E＝`todo-daily-reward-rerun-20261031.md`（原 item：重做每日收取／呼叫點 G5）
- S＝`todo-taskpanel-slow-open-20261101.md`（新：任務面板開啟慢；由 E 拆出）
- P＝`todo-taskpanel-per-tab-completion-judgement-20261101.md`（新：逐分頁完成判定；由 E 拆出）
- D＝`todo-mail-receive-unswipeable-promo-pack.md`：主 item 計數 0 筆；僅作「參照」。O1-07（10-30 account2 mail_receive timeout）的 MRStuck 截圖右視窗為促銷包裹「橫向滑動來開封」畫面，與 D 同型，該 finding 的主 item 仍為 A，參照欄標 D。

規則：每個 finding 只有一個「主 item」（計數一次）；「參照」欄僅表示該 item 也提到，不重複計數。

## 1. O1（17）

| 編號 | 函式 | 處置 | 主 item | 參照 |
|---|---|---|---|---|
| O1-01 | daily_get | defer | B | |
| O1-02 | daily_get | defer（邊界案例 B2） | B | |
| O1-03 | daily_reward | defer | P | E |
| O1-04 | daily_reward | defer | P | |
| O1-05 | mail_receive | defer | A | （Contract O3 信箱組亦列；計一次） |
| O1-06 | daily_reward | defer | P | |
| O1-07 | mail_receive | defer（邊界案例 B1） | A | D（同型畫面）；（同上） |
| O1-08 | daily_get | defer | B | |
| O1-09 | daily_reward | defer | P | |
| O1-10 | daily_get | defer | B | |
| O1-11 | daily_reward | defer | P | |
| O1-12 | daily_get | defer | B | |
| O1-13 | daily_get | defer | B | |
| O1-14 | daily_reward | defer | P | |
| O1-15 | daily_reward | defer | P | E |
| O1-16 | mail_receive | defer | A | （同上） |
| O1-17 | daily_reward（timeout） | **fix**（既有 `daily_reward_v2` 承接，R1 保留；無新 diff） | E | P、C |

小計：A 3、B 6、P 7、E 1＝17。

## 2. O2（38）

| 行 | 處置 | 主 item | 參照 |
|---|---|---|---|
| L955 | defer（邊界案例 B2） | B | |
| L956 | accept | B | |
| L960 | accept | B | |
| L964 | accept | B | |
| L966 | defer | B | |
| L967 | defer | B | |
| L988 | accept | B | |
| L998 | accept | C | |
| L1001 | accept | C | |
| L1005 | accept | C | |
| L1014 | **fix**（既有 v2 承接） | C | E、P |
| L1023 | accept | C | |
| L1028 | accept | C | |
| L1033 | accept | C | |
| L1035 | accept | C | |
| L1037 | accept | E | P |
| L1066 | accept | P | |
| L1075 | defer | P | |
| L1093 | defer | P | |
| L1098 | defer | S | P |
| L1133 | accept | P | |
| L1139 | accept | P | |
| L1141 | defer | P | |
| L1147 | accept | P | |
| L1148 | defer | P | |
| L1149 | defer | P | |
| L1154 | defer | S | P |
| L1159 | defer | P | |
| L1164 | accept | P | |
| L1165 | defer | P | |
| L1182 | defer | A | |
| L1183 | defer | A | |
| L1189 | accept | A | |
| L1193 | accept | A | |
| L1370 | defer | B | |
| L1394 | **fix**（既有 v2 承接） | E | P、C |
| L1399（G5） | defer＋R1 | E | P |
| L1410 | defer（邊界案例 B1） | A | D |

小計：A 5、B 8、C 8、E 3、P 12、S 2＝38。（2 fix、19 accept、17 defer。）

## 3. O3（F1–F7；來源 `mail_probe\trial_table.md` §5）

| # | 處置 | 主 item |
|---|---|---|
| F1 | defer | A |
| F2 | accept | A |
| F3 | accept | A |
| F4 | accept | A |
| F5 | defer | A |
| F6 | defer | A |
| F7 | accept | A |

小計：A 7（3 defer、4 accept）。

## 4. 本次新增的事實（不屬 O1／O2／O3 計數，但寫入 item）

| 事實 | 來源 | 主 item | 參照 |
|---|---|---|---|
| F-O4-1 面板空白快照／step0、1 | `o4\finding_map.md` §4 | S | P |
| F-O4-9 面板開啟耗時 11／11／9.5／8.9 s | 同上 | S | |
| F-O4-2 step 序號與畫面差一格；一覽／每日內容未出現 | 同上 | P | |
| F-O4-3 visited=6 含空白快照 | 同上 | P | |
| F-O4-4 全部領取皆灰、teal 全 0（代理未標定） | 同上 | P | |
| F-O4-5 特級鎖定列 | 同上 | P | |
| F-O4-6 必得／得卡挑戰下方列未見 | 同上 | P | |
| F-O4-7 account2 紅色「!」徽章 | 同上 | P | |
| F-O4-8 `claimed=True` 與 `total_claims=0` 同在 | 同上 | P | E |
| O6b 今日免費禮物已兌換（N/A） | `o6\o6_record.md` | B | |
| 樣板 1789823221157.png 在正常商店面板亦命中 0.993／0.992 | 同上 §2.1 | B | |
| 商店面板樣板 22.8／23.8 s 才出現 | 同上 §2.1 | B | S |
| O5b 合格 run 0／3 | `o5\runs_table.md` | A | |

## 5. 核對
- O1：3＋6＋7＋1＝17 ✓（1 fix＋16 defer）；O2：5＋8＋8＋3＋12＋2＝38 ✓（2 fix＋19 accept＋17 defer）；O3：7 ✓。
- 原 E 的兩個症狀已拆成 S（面板開啟慢）與 P（逐分頁完成判定），E 頂端有雙向連結。
- fix 的 3 筆（O1-17、L1014、L1394）屬同一組三件套，由既有 `daily_reward_v2`（R1 保留）承接，無新 diff；主 item 分別為 E、C、E。
