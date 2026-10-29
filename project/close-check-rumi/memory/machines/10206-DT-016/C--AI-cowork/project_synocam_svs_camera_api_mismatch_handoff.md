---
name: project-synocam-svs-camera-api-mismatch-handoff
description: synocam-web-ui-autotest svs-camera-api-mismatch 修復專案 pointer；使用者 2026-09-18 正切換到另一台電腦接手，權威進度見遠端 backlog item
metadata: 
  node_type: memory
  type: project
  originSessionId: 21074e93-f4b5-42e6-84b7-174b8ac7be57
  modified: 2026-10-02T04:25:36.725Z
---

**專案位置【2026-10-02 更新】**：claude-skills repo 已退役（清空至只剩 `.git`/`.gitignore`），內容已確認搬到新 `agent-workspace` repo（host `rumi725p.synology.me:23231`，`root`/`~/.ssh/id_ed25519`，root `/home/jenkins/agent-workspace`），拿掉了舊 `02-project/repeatable/` 前綴：
- 權威進度文件：`synocam/synocam-web-ui-autotest/runtime/items/test_0002_0003_0005_0007-2026-0916-cross-device-svs-get-camera-info-onvif-attributeerror.md`——SynoCI 驗收 Run 結果、逐裝置 PASS/FAIL、交接摘要都在這份，接手前先讀這份，不要用這則 pointer 或對話記憶假設現況。
- Contract：`07-plans/svs-camera-api-mismatch/svs-camera-api-mismatch.md` 這個路徑**尚未驗證**是否隨之搬到 agent-workspace（`07-plans/` 不屬於 `<bucket>/<name>/` 專案結構，可能落在別處或仍待遷移），接手前先 SSH `find` 確認實際位置，不要照抄此路徑。

**2026-09-18 收尾時的關鍵未結事項**（切換機器時務必留意，避免遺失）：
- 外部 repo `/home/jenkins/SynoCam/source/synocam-web-ui-autotest` 的 `dev` 分支領先 `origin/dev` **2 個 commit 尚未 push**：`eee33f1`（test_0047/0050 H101 retry 修法）、`f0b4592`（本專案 get_camera_info/add_camera_by_onvif 修法）。換機前建議先確認是否已 push，未 push 會有遺失風險。
- 同一 repo 工作樹上還有**完全未 commit** 的改動（`SynoTest/jenkins_job.yml`、`SynoTest/subsuite/test_camera.py`，FisheyeCam streaming 支援＋`setUpClass` version 來源變更），不屬於本專案任一 Contract 範圍，author／意圖未確認，需接手者查明是否為有意保留的進行中工作。
- DC400 `test_0007` 的 `WebAPIError code 400` 根因未查明，是本專案 O2/O3 GREEN 判定的最高優先缺口。
- 另有兩個因驗收 Run 過程新發現、已分別立案但尚未處理的問題：`test_0027-2026-0918-dc400-get-info-no-retry-cascade`（`get_info()` 缺 retry）、`test_0024_0039-2026-0918-cross-device-1800s-reset-timeout`（BC500/FC600 共用鎖逾時）。

**Why**：這是一個持續迭代、跨機型驗收耗時（單輪約 1h53m）的修復專案，使用者本次明確表示要換到另一台電腦接手，細節放 MEMORY 會很快過期又跟專案內容重複；固定「MEMORY 只留 pointer + 換機當下的風險清單，實質內容一律進專案」（呼應 [[feedback-project-env-rules-go-to-project-content]]）。

**How to apply**：使用者提到「SynoCI」「svs-camera-api-mismatch」「test_0047」「camera_quick_addition」「DC400 400 錯誤」等關鍵字，或提到「接手」「換電腦」相關字眼且上下文是這個專案時，先讀上述權威進度文件，並優先提醒「兩個 commit 尚未 push」這件事（風險最高、最容易被忽略）。
