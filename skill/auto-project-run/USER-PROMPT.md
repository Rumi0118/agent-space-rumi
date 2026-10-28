# USER-PROMPT

append-only 使用者原話紀錄。

---

## 2026-10-20

把 archive_item.py 走 asset-set 交付進 agent-space-rumi

---

## 2026-10-22

auto-project-run 是在 /home/jenkins/agent-space-rumi，這邊我個人使用專案可以直接修改沒關係，改好就 commit push

---

## 2026-10-22 (project-run)

處理這一項：讓 agent-space-rumi 的 /auto-project-run 步驟 2 與 archive_item.py 依判定產出 done-／dropped-／merged- 三種封存前綴，條文對齊 asset-set §1，並讓下次 asset-set 改封存慣例時下游能被發現

## 2026-10-22

處理這一項：讓 STATE.md 表頭「（N 項）」計數不再靠人手維護——project-run 的 check-state-items-consistency.ps1 對表頭含「（N 項）」的表比對 N 與表內 item 列數，不符時回報（例如 COUNT-MISMATCH: <表頭> header=N rows=M，exit 1），-FixOrphan 補列後同步更新 N；auto-project-run 的 archive_item.py 搬列時同步更新兩張表的 N（依其 SKILL 規則修 task 重新產生，不手改函式）；或改為拿掉表頭計數由腳本輸出（Plan 擇一）。驗收：新增的 self-test 案例 GREEN、對本專案跑一致性檢查 exit 0 且無 COUNT-MISMATCH

做錯了就重新把它做好

---

## 2026-10-23

加一項檢查
就是檢查 item 修改的範圍是不是這個專案的負責範圍
如果不是的話要改移動到負責的專案去
不知道移動到哪裡就用 ask 問

---

## 2026-10-23（確認改動結果）

4. 開頭的「不中途問」是指 project-run 不中途問
這應該在 auto-project-run 就問清楚

其他符合

---

## 2026-10-24

幫我在 /home/jenkins/agent-space-rumi/commands/auto-project-run.md
加一個步驟
處理 ## 2. 封存 和 ## 3. 機制化
這個時候也做
把可以一起處理的 item 合併成同一個

---

## 2026-10-27

處理這一項：讓封存工具（archive_item.py）和一致性檢查（check-state-items-consistency.ps1）支援本專案的 runtime/items 結構；Contract 已定案（審查第 3 輪 PASS），baseline 已記，從 execute-division 接續


---

## 2026-10-27

幫我在 /auto-project-run 檢查 item 步驟的時候，這邊加要做
/home/jenkins/agent-framework/skills/simply-check 檢查

---

## 2026-10-28

幫我修改一下 auto-project-run
裡面 /project-run prompt 要處理的那一個就不要再等本地AI了，效率差
