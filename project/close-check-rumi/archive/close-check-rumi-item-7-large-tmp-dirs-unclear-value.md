# 大型舊 tmp/ 暫存資料夾是否仍有價值，無法單靠檔案系統判斷

## 現象

`C:\ClaudeCode\tmp\` 下有數個體積很大、時間偏舊的暫存資料夾，例如：

- `close-session-20260912`（207M，日期是 2026-09-12，距今 18 天）
- `ak-clone`（146M，疑似 agent-knowledge 的暫存 clone 鏡像）
- `aw-clone`（78M，疑似 agent-workspace 的暫存 clone 鏡像）

## 為什麼我沒有能力處理

單靠檔案系統資訊（時間戳、大小、資料夾名稱猜測用途）無法判斷這些是否還被排程工作
（scheduled task）、其他 session，或未來某個計畫引用；也不知道建立當時的完整脈絡
（哪次任務建的、原本打算做什麼)。依疊加規則 3「只刪零價值本地檔……遠端已有 commit 不算
零價值的理由」，在無法確認「這份本地內容已無額外價值」之前，不能自行判斷刪除，需要
使用者確認這些資料夾的用途/現況後才能歸類為可清理。

## 目前處置

僅列為 Intent 4（本地殘留待清）候選項目，通報大小與路徑，不自行刪除或搬動。

## 來源

2026-09-30 `/close-check-rumi` 執行時發現（`du -sh` 掃描 `C:\ClaudeCode\tmp\`）。

## 2026-09-30 補充（第十五次執行）

本輪在這台機器（`C:\Users\User\...`）的 `C:\ClaudeCode`（非 git repo，session 主要工作目錄）
根目錄下做了同性質的盤點，範圍與規模比本項目原記載的 `tmp\` 子目錄更大：

- 全目錄共 811 個項目（不含 `.`/`..`/`.claude`），`du -sh` 總計 872MB。
- 其中 34 個檔案（18 個檔名 + 對應 `.basehash` 側車檔）可確認是本 session 稍早已完成並驗證
  發布的 `project-run` 退場改寫工作留下的暫存草稿/狀態檔（`_pr_*`/`_verify_*`/`_cc_*`/
  `_asset_set_skill.md` 等），已逐一核對確定零額外價值後刪除，刪除後複查全數不存在，無 hook
  攔截。
- 另有約 140 個同樣是今天日期的檔案／目錄（`_base_*`/`_new_*`/`_tmp_*`/`tmp_awm_*`/
  `tmp_csc_*`/`tmp_wikisave_*` 等，以及 `build`/`tmp`/`tmp-close-check` 目錄），研判是其他
  併發 session 當天的暫存工作，本輪比照既有節制原則（不代為處理其他 session 進行中內容）未觸碰。
- 剩餘約 774 個項目日期落在 09-07～09-17，是比本項目原記載的三個 `tmp\` 子資料夾更早、更大量的
  舊積壓（`.qa-review-contract.md`、`.scratch-sgb-readme-consolidate*.md`、`.tmp-archive-src/`、
  `.tmp-case-files/` 等數十個 `.tmp-*.md`），同樣無法單靠檔案系統資訊判斷是否仍有價值，本輪未
  觸碰，與本項目原記載的成因判斷（無法排除排程工作/其他 session/未來計畫引用）相同。

結論與本項目一致：僅本 session 能明確歸屬且驗證零價值的部分已清除，其餘（無論是今天的其他
session 暫存還是更舊的積壓）維持待使用者確認用途後才能歸類為可清理，不擴大本項目既有結論。

## 2026-10-01 已關閉

重新查核：原記載的三個資料夾（`close-session-20260912`、`ak-clone`、`aw-clone`）已自然消失，
本機 `C:\ClaudeCode\tmp\` 下已不存在。

查核過程中另外發現一個不在原記載範圍內、更大的舊資料夾 `claude-skills-cleanup-20260911`
（2026-09-11 建立，833M）。經使用者確認用途與處置方式（「都壓縮封存到
`\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp`」），已完成搬移：

- 使用者指示把這個搬移流程做成正式治理資產，而非即興手動指令——已在
  `agent-space-rumi/skill/synology-agent-script` 新增 `archive-move` action
  （commit `f77e5d8`：壓縮→複製到 NAS 網路分享→SHA256 核對→核對通過才刪除本機原始資料夾
  ＋本機 zip），並同步修正該 script 的 Purpose／SKILL.md 定位描述（原先被切成「只管
  skills-index/project-memory」範圍過窄，修正為「通用本機檔案操作，git/ssh 操作委派
  synology-git-backend.ps1」）。
- 用新 action 實際執行一次：`claude-skills-cleanup-20260911` 已搬移至
  `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\claude-skills-cleanup-20260911.zip`，
  SHA256 `CB756925796E0D7BFFFD5189414839CA283A356D21731703B846910DE447DBE1` 核對通過；
  本機原始資料夾與本機 zip 副本皆已刪除，複查 `C:\ClaudeCode\tmp\` 確認無殘留。

本項目原記載範圍（三個資料夾＋新發現的這一個）已全數處置完畢，關閉。2026-09-30 補充段落中
提到的「約 774 個 09-07～09-17 舊積壓項目」不在本項目原記載範圍內，且同樣無法單靠檔案系統
資訊判斷價值，維持待使用者後續另行確認，不在本次關閉範圍內。

## 2026-10-02 補充（這台機器 `C:\Users\Synology\...`，與上述兩則補充分屬不同機器）

本輪 `/close-check-rumi` 在這台機器（`C:\Users\Synology\...`）執行時，對本機
`C:\ClaudeCode` 做了同性質盤點：

- `C:\ClaudeCode` 根目錄約 38 個項目。
- `C:\ClaudeCode\tmp\` 約 352 個項目。
- `C:\ClaudeCode\tmp-fetch\` 約 25 個項目。
- 橫跨多個日期、多個過去 heavy-path 專案執行留下的草稿/狀態檔，本輪因 session 經歷過一次
  compaction，對 compaction 之前各檔案的發布/價值狀態缺乏第一手掌握，依疊加規則 3 的嚴格
  門檻（「遠端已有 commit」不算零價值理由），判斷無法在本輪安全地逐一核對後批次刪除，未觸碰。
- 本輪僅就本輪自己新建、且已驗證內容確實完整發布到遠端 commit 的少量草稿檔（`ccr-item-45.md`、
  `close-check-rumi-item-45-*.md`＋其 `.basehash`、`wiki-session-20261002-122955-*.md`）逐一
  核對後刪除，複查確認不殘留；這部分已超出本項目可自行處置範圍（屬於明確歸屬本 session 且驗證
  零價值的子集，與 2026-09-30 補充段落所述原則一致）。

與既有兩則補充共同確認：跨機器、跨時間反覆出現「本地暫存檔案大量積壓、無法單靠檔案系統資訊
判斷去留」是這個清理流程的結構性缺口，不是單次執行的偶發現象。建議使用者裁示是否要建立一個
更系統化的機制（例如：草稿檔案統一標記來源 session/已發布 commit hash 的 metadata 慣例，讓後續
任何一次執行都能不靠「記得當時脈絡」直接核對去留），而非每次 `/close-check-rumi` 都重新面臨
同樣「無法確認、只好跳過」的僵局。本次不擴大既有結論，維持待使用者確認用途後才能歸類為可清理。


## 2026-10-03 補充（這台機器 `C:\Users\User\...`，另一次執行）

本輪 `/close-check-rumi` 在這台機器執行時，再次觀察到 `C:\ClaudeCode` 根目錄下長期以扁平
方式堆積大量跨 session 的 `tmp_*`/底線開頭暫存檔與資料夾，橫跨 2026-09-29 至 2026-10-03
多個日期，無資料夾分類慣例，規模已達需要專案層級稽核的程度（性質類似既有
`reference_asset_storage_path_executions-dir` 記憶所述的 Execution Context 目錄治理需求）。

與既有三則補充（2026-09-30、2026-10-01、2026-10-02）結論一致：單靠檔案系統資訊無法判斷
這些是否仍有排程工作/其他 session/未來計畫引用，本輪未觸碰、未擴大既有結論，維持待使用者
確認是否要建立更系統化的草稿檔案 metadata 慣例（例如標記來源 session/已發布 commit hash），
而非每次執行都重新面臨同樣的盤點僵局。

## 2026-10-04 已解決（使用者裁示：一律壓縮封存，不需另建 metadata 慣例）

使用者澄清這個結構性缺口其實已有裁示，不是待裁示狀態：**凡無法確認可安全刪除的本地暫存內容，
一律壓縮封存到 `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp`，不需要另外設計草稿檔
metadata/provenance 慣例來判斷去留**——與 2026-10-01 關閉段落已示範過的 `claude-skills-cleanup-20260911`
處理方式（`synology-agent-script` 的 `archive-move` action：壓縮→複製到 NAS 網路分享→SHA256
核對→核對通過才刪除本機原始資料夾＋本機 zip）相同，差別在於這是**一般性政策**，往後任何一次
`/close-check-rumi` 再遇到無法確認價值的本地暫存積壓，直接套用同一套 `archive-move` 流程封存即可，
不必每次都停下來問、也不必再花心力設計一套新的 metadata 追蹤機制。

本項目原先反覆記錄的「結構性缺口」（2026-09-30、2026-10-02、2026-10-03 三則補充）本質上是
「不知道該用什麼規則決定去留」，現在規則已經確定（無法確認就封存，不是判斷式的刪除），缺口本身
已解除，結案移至 `archive/`。後續任何機器、任何時間點再發現同類大型暫存積壓，直接用既有
`archive-move` action 處理即可，不需要重新開一個 close-check-rumi 項目討論方法論。
