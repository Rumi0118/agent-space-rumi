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

---

## 2026-10-29

我想要修改 /home/jenkins/agent-space-rumi/commands/auto-project-run.md 的使用方法
我預期會這樣用

1. 我會開 Opus 來做整理和裁決，有問題 agent 用 ask 逐條問我，結果紀錄回 item
2. 我會開 sonnet 用來執行，我希望他是直接一項一項逐項自己跑，只有在完全沒有項目可以跑的時候才會 stop，遇到問題就是紀錄回 ITEM 等我裁決，然後接著做下一項

（設計確認）同一支 command＋模式參數；Sonnet 先跑沒有佇列 task 的；Opus 結束時：
都記錄到 item 裡面
這樣 sonnet 跑到那個項目直接讀 item 就可以自己處理
這樣可以不需要再貼 prompt 這個溝通步驟

---

## 2026-10-29（結構分離）

/home/jenkins/agent-space-rumi/commands/auto-project-run.md 
現在裡面步驟很多
會需要分離一下
那些是 run 需要做的步驟
那些是 review 需要做的步驟

---

## 2026-10-29（run 跑一項就停）

我執行了
/auto-project-run /home/jenkins/agent-space-rumi/project/memory-consolidate --run

我預期他會一直跑下去
結果他跑了一項就停下來了
我該怎麼辦

（確認修法）好 現在改

---

## 2026-10-30（run 跳過可跑 item 的機制）

根據 /home/jenkins/agent-framework/commands/simply-check.md 原則
上面這個問題怎麼調整比較好

（確認修法）先改機制
提案 1 照你說的方式修改

（提案 1 內容：在 run-8 前加一道腳本檢查。列出可跑的 item，扣掉本 session 已處理的，若還有剩，就拒絕輸出 run-8（印出剩餘清單並要求回 run-1）。採用的方式：不另加關卡，把 run-1 的列表改成腳本，run-8 只能在腳本輸出 0 項後進入；並刪掉「本 session 已處理過的 item 不再列入」。）

---

## 2026-10-30（每個 item 一個新 process）

我在想或許是要求內容CONTEXT太長
有沒有方法讓他一次處理一個 ITEM 結束後
要處理下一個先把上一個 ITEM 相關的內容丟棄不留在 CONTEXT
類似這樣的處理會不會有幫助

（確認修法）先做 方案 A：外層用腳本跑迴圈，每個 item 開一個新 process 就好

## 2026-10-30

```
結果他還是做了一項就停下來了
```

```
把 run_loop.py 退掉
revert 到原本的方式
```

（run_loop.py 以巢狀 `claude -p` 開 process，在桌面 app 由 host 管理登入的環境下回 Not logged in，無法使用；撤回後 run 模式回到對話內 run-7 迴圈。）

---

## 2026-10-30（本地佇列撤下只對本輪有效）

> 10 個 item 的 task 收回時都是 BLOCKED，已經從佇列撤下（purge）。這 10 個 item 都已交給 /project-run 自己做，所以沒有重新上佇列，也沒有切新的 task。各 task 的狀態寫在各 item 的 Session Log。
>
> 這不對，還是都要上佇列，等真的 project 實作到那一項再去停止
> 機制該怎麼改

（第一段是 Claude 的結語，使用者引用後回覆；對 Claude 提出的修改方向回答：）

> 對 要照這樣做
> 記錄成 ITEM
> 給我 prompt

（採用的方式：run-3 的撤下只對本輪 `/project-run` 有效，標記寫「本輪 run 撤下（日期）」；run-5 結果不是 DONE 時刪掉標記、item 回到待辦；review-4 明寫舊標記字樣不是跳過的理由。）

---

## 2026-11-02（待裁決要附已試與出處）

（使用者引用 Claude 對 2026-11-01 run 模式寫下 4 條待裁決的檢討：沒試現成工具就寫待裁決、推翻 item 已裁決的「每次都查」、處理方式新增機制、同一段待裁決貼到多個 item；並附 5 條機制提案。使用者回覆：）

> 我現在是要建立機制
> 你處理方向不要錯誤
> 這個幫我在 /home/jenkins/agent-space-rumi/project/space-install
> 加一個 item 然後解決他
> 記得參照下面方式處理，不要把機制變複雜
> /home/jenkins/agent-framework/commands/simply-check.md
> 先整理狀況在一開始先把需要確認的用 ASK 問我

（Claude 提出最小改法：只改 `commands/auto-project-run.md`，待裁決格式加「已試」「出處」兩欄、不得與已裁決矛盾；review-1 收待裁決時，缺這兩項或與已裁決矛盾的條目不問，改成 `- [x]` 寫「無效待裁決」。不採腳本、subagent、跨 item 比對。使用者在 AskUserQuestion 的回答：）

> 機制範圍：照最小改法（建議）
> 既有 4 條：交給下一輪 review（建議）
> 執行流程：改完跑 /simply-check 就收

## 2026-11-02（本地佇列要獨自完成 item）

> 另外現在上佇列只有切細嗎
> 切細的本意就是要讓他細到本地佇列也能處理
> 切細不是最終目標
> 最終目標是讓本地佇列能獨自完成 item
> 幫我依照這個目標做修正規劃

AskUserQuestion「要走 /project-run 的 item，也要先讓本地佇列把工作做完嗎？」的回答：

> 也套用

（採用的方式：review-4 分列拆到底，label 只有本地／決定；run-2 不選本地佇列還沒做完的 item，不等也不撤；run-3 只回收，`/project-run` 只做 Contract 與 gate。）

## 2026-11-03（run 的結局與個人指令）

> 檢查規則驗證都是為了把錯誤的路線封死避免走錯路

> auto-project-run 只是我自己個人使用的習慣

（採用的方式：run-5 不收斂不加待裁決，由下一個 agent 換做法接手，只有 BLOCKED 才加；原話來源見 agent-workspace item `todo-project-run-guide-agents-to-done-20261102`。）

## 2026-11-02（機制類放 agent-framework，個人習慣放 rumi）

> /home/jenkins/agent-space-rumi/commands/auto-project-run.md
> 只是我習慣的入口，理論上不會給其他人用
> 機制類的應該要在 /home/jenkins/agent-framework
> 幫我在審核檢查一下有沒有放錯位置

> 記成 item，跟主 item 一起處理

> 記得依照 SPEC 做事
> 公用機制和私人習慣分界在 SPEC
> SPEC 裡面的內容應該都在  /home/jenkins/agent-framework
> 我自己個人習慣才歸到 /home/jenkins/agent-space-rumi/commands/auto-project-run.md

## 2026-11-09（run 模式半途停下，改用 hook 擋，與 project-run 分開）

> 他已經是新 session 我只下了第一段話
> 就是 token-saving --run，所以不會有過往 CONTEXT 汙染問題
>
> 下面是他的回應
> 依照 /simply-check 的前提我應該怎麼修正機制避免一樣問題再發生

> project-run 是公用的在 /home/jenkins/agent-framework 用 framework-install
> auto-project-run 是我個人使用習慣在 /home/jenkins/agent-space-rumi 用 space-install
> 可以用 hook 但是兩個不要混在一起

> 上面好幾個問題都是切分給本地 AI 的問題
> 1.
> 這種分切規則作法都幫我做成機制 ITEM 記錄在
> /home/jenkins/agent-workspace/asset-maintain/token-saving
> 2.
> project-run 執行的時候做回收之後就直接處理 item 目標
>
> 分切的責任歸類是 /home/jenkins/agent-framework/commands/local-item.md 的職責

## 2026-11-10（run 模式沒跑到 0 就停：hook 只認 list_runnable.py 的最後一次 count）

> 他上次跑也沒有跑到0就停下來了
> 為什麼

> 照流程修然後加到 /space-install

## 2026-11-10

為什麼 item 沒有收斂變少
改怎麼改善能夠真的把 item 完成結束

必要的時候是可以改 SPEC
現在我們的目標是希望每次的 review 和 run 之後
可以確實解決實際問題
而不是一直在處理機制上面打架
機制是為了審核和避免處理目的偏離

你重新整理思考處理方案給我

（方案：檢查只看本次改動、既有紅不擋不開 item、review 的 simply-check 只看執行指示與 Contract、排序拿掉未處理 no 插隊、新發現併進既有 item、每輪回報新開／結案數）
這些修正是修在哪裡
修在 project-run 還是修在 auto-project-run

上面的都先直接修進成果
免得 project-run 自己打架

## 2026-11-10（既有紅另開 item 優先處理）

1. 檢查只看這輪改動，既有紅不擋、不開 item

這種既有的紅
之後都把解決這個紅的 item，做高優先權先處理

2026-11-11（要裁決的理由也要過 simply-check，逐字）：

> agent 需要裁決的理由也要經過 /simply-check
> 避免各式各樣的推託
>
> 這部分我預期是改在 project-run

對本資產的影響：`commands/auto-project-run.md` 的 `## 待裁決` 格式與 run-4 改為引用 `[[project-run]]` SKILL 第 6 節的 simply-check 檢查，不另訂規則。

## 2026-11-02（review-4 漏上本地分類 task）

> 為什麼沒有新的 本地佇列

> 我是要問機制問題
> 你憑藉什麼跳過了上本地柱列

> 怎麼解決這個問題
> 我有四台 PC 都要套用

> 先確定修法可以解決跳過的問題
> 接著盡可能滿足
> /home/jenkins/agent-framework/commands/simply-check.md

## 2026-11-11（review-4 改用 split-all）

上面兩項的處理重點不要搞錯了
我們的目標是希望本地AI分擔工作自主完成任務
不是叫你手動要求跑 /local-item，要從機制規範處理
處理好再重跑一次看新的機制造成的結果有沒有符合我們的需求
所以要求跑 /local-item 這部分要拿掉

## 2026-11-12（review 要先問 project-run 開跑前的問題）

來由：execute-item-tdd-maintain 的 `--run` 有 20 項在 run 才以「要改 agent-framework、沒有授權」寫進待裁決；review 寫執行指示前沒對照 `[[project-run]]` SKILL 第 6 節。逐字：

> 這個要問
> 那為什麼 auto-project-run 在 review 的時候沒有先問

> 這樣只解決單一事件
> 應該是 project-run 會有寫先問的內容
> auto-project-run 是每一項 project-run 的總集合應該都要會問
> 為什麼上一輪 review 沒有問這一項

對本資產的影響：review-5 寫執行指示前，照 `[[project-run]]` SKILL 第 6 節的每一種開跑前情況逐條判斷，成立的在 review-7 問。

## 2026-11-12（授權一次問完、收回常駐授權）

> 1.
> project-run SKILL 第 6 節第 1 點「改共用治理檔且沒有常駐授權時，開跑前問
> 這個要留存
> 2.
> 要改的是 auto-project-run 需要把這一輪該做的授權一次問完
> 不是重複來回
> 3.
> 另外自動授權修改的部分目前有哪幾個，我覺得該收回，改成每次 run 都單次授權，而不是永久授權

對本資產的影響：review-7 新增「授權題一次問完」：本輪所有要使用者授權的落差（含 review-4 遇到的）併成一題問，授權只對本輪有效，不寫成常駐授權。

## 2026-11-27（用引導取代封堵）

> 不要用封堵的方式去做，看有沒有辦法用引導的或者其他方法
> 跑的 session 回下面的內容不做事
> 我們要處理機制讓他不再這樣做

對本資產的影響：`script/list_runnable.py` 最後多印一行 `NEXT:` 直接寫出下一步；`commands/auto-project-run.md` 的 run-1／run-2 指向該行，並新增一段說明每步結果寫回 item、自動壓縮後與下次 `--run` 都從 item 記錄接續；不新增 hook 或禁止句。

## 2026-12-16（拿掉 --run 與 review，改成挑一項執行）

> 幫我修改 /home/jenkins/agent-space-rumi/commands/auto-project-run.md 的行為
> 原本是掃描全部
> 然後 --run 是跑全部
> 現在幫我改掉
> --run 就拿掉
> "/auto-project-run project" 就是從 project 裡面幫我挑一項 item 出來執行
>
> 把這件事情做成一個 ITEM
> /home/jenkins/agent-space-rumi/project/space-install
> 然後 /project-run 執行

對本資產的影響：`/auto-project-run <專案>` 只從專案挑一項 item 執行，沒有 `--run` 與 review 模式；`script/list_runnable.py`、Stop hook 與其註冊、鎖定舊行為的自測一併移除。
