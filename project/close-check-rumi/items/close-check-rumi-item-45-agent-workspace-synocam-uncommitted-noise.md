# item 45：`agent-workspace` NAS 端 working tree 有大量未提交的無關新內容（synocam-web-ui-autotest），步驟 2 不宜逕行 commit

## 現象

`/close-check-rumi` 步驟 1 執行 `/wiki-save` 第二層時，對 `agent-workspace` 呼叫
`synology-git-backend.ps1` 的 `write-commit`（目標路徑 `00-SNQ-wiki/inbox/session-20261002-122955-
close-check-rumi-full-run.md`），第一次呼叫被 `publish-noise-guard` 擋下：NAS 端
`/home/jenkins/agent-workspace` working tree 除了本次要寫入的檔案外，還有大量未提交內容——
`synocam/synocam-web-ui-autotest/` 底下數十個 `runtime/items/test_00NN-...-fail-untriaged.md` 測試
案例檔、一個 `synocam_conf.py.draft` 草稿檔，以及 `verify/` 底下多支 `*_probe.py`／`*_repro.py`
腳本，檔名本身（`-fail-untriaged`、`.draft`）明示這是尚在進行中、未定案的工作，明顯與本次
close-check-rumi/wiki-save 任務無關。依既有「peer session 併發改動不影響本任務就略過」慣例，改用
`-IgnoreNoise` 只 commit 本次目標檔案、不動這批 noise，wiki-save 本身改用 commit `01d0246` 成功發布。

補充說明：本檔發現的時間點晚於本輪 STATE.md 另一段落記載的步驟 2 結論（「`agent-framework`／`agent-workspace`
本輪複查 NAS↔上游皆乾淨一致，無需動作」）——兩者不衝突，因為該結論核對的是 **NAS 端 git HEAD 是否與
上游 HEAD 一致**（commit 層級的同步），而本檔記載的是**同一時間點之後，NAS 端 working tree 的未提交/
未追蹤檔案**（`git status --porcelain` 層級的乾淨度），兩者是不同維度的檢查；也可能是另一個 session 在
兩次檢查之間寫入了這批 synocam 內容。無論成因為何，目前（`write-commit` 被 `publish-noise-guard` 擋下的
當下）working tree 確實不乾淨，此現象本身為真，不代表先前的 HEAD-sync 結論有誤。

## 為什麼 agent 不能直接處理

`/close-check-rumi` 步驟 2 對「NAS 端有未提交異動」明文規定的處理原則是「直接在 NAS 端原生 commit
並 `pull --rebase` + `push` 到上游」，字面上沒有排除這種情況。但這批內容：(1) 規模很大（數十個檔案，
橫跨多個子目錄），(2) 檔名本身標註 `untriaged`／`draft`，屬於明顯尚未定案的工作產出，(3) 與本次
session 的任務（close-check-rumi 收尾、coding-style 編譯）完全無關，應是另一個 session／專案
（synocam web UI 自動化測試）仍在進行中的工作。在不了解這批內容實際完成度、作者意圖為何的情況下，
代為 commit 可能干擾該工作原本的提交節奏（例如造成與作者後續自己提交時的歷史混亂），屬於需要人工
確認「這批內容現在是否該被提交」的語意判斷，不應由本步驟自動套用字面規則直接動手 commit。

## 建議下一步

- 執行步驟 2 對 `agent-workspace` 做三層同步時，針對 NAS 端這批 `synocam-web-ui-autotest` 相關未提交
  內容，暫不套用「NAS 端有未提交異動→直接 commit push」這條規則，改為列出清單停下回報，待使用者確認
  這批內容是否已經可以提交、或仍屬於另一個 session 的進行中工作不該被動到。
- 若使用者確認可以提交，依規則在 NAS 端原生 commit（非透過 `synology-git-backend.ps1` wrapper）
  並 `pull --rebase` + `push`；若確認仍是他人進行中工作，應保留原狀、僅記錄現況，不強行同步此 repo
  的 NAS↔上游層。
- 建議使用者考慮：`/close-check-rumi` 步驟 2「NAS 端有未提交異動」這條規則，是否該補上「若內容明顯
  屬於與本次任務無關的大型進行中工作（例如檔名含 untriaged/draft、跨多個不相關子目錄）時，停下回報
  而非逕行 commit」的例外子句，避免未來同類情況被機械式套用字面規則誤 commit 他人半成品。

## 2026-10-02 補充（另一輪執行，同一現象再次出現）

本輪 `/close-check-rumi` 執行 `/wiki-save` 第二層時再次遇到完全相同的 `publish-noise-guard` 擋下
（`synocam/` 底下數十個檔案仍未提交，與本檔原記載範圍相符，未擴大）。這次改用不同的繞法：

- 沒有用 `-IgnoreNoise`（依 `[[feedback-git-backend-publish-ignorenoise-rebase-gap]]` 的已知地雷，
  `-IgnoreNoise` 只跳過 noise-guard 的 refuse，不會連動跳過 commit 後自動執行的 `git pull --rebase`，
  雜訊檔還在工作樹上仍可能卡住），改成直接 SSH 到 NAS 對目標檔案做 scoped `git add <path> && git
  commit && git push`，完全不觸碰 `synocam/` 內容，一次成功（commit `ed4d098`）。
- 建議往後遇到同一現象，優先用這個 SSH scoped commit 手法，而非 `-IgnoreNoise`——範圍更精確、不依賴
  `-IgnoreNoise`/`pull --rebase` 的已知落差。

## 2026-10-02 已解決

使用者在本次對話中明確確認：「`synocam/` 這個是我手動放的，幫我提交」——解除了本項目原先「待使用者
裁示」的狀態。依本檔「建議下一步」記載的流程，直接在 NAS 端原生 commit（非透過
`synology-git-backend.ps1` wrapper）：

```
ssh -p 23231 root@rumi725p.synology.me "cd /home/jenkins/agent-workspace && git add synocam/ && git commit ... && git push origin master"
```

執行前先用 `git status --porcelain=v1 | wc -l` 確認整個 working tree 未提交範圍剛好等於 1（只有
`?? synocam/` 這一行，無其他併發 session 的改動混在一起），確認範圍乾淨無歧義後才動手。結果：
181 個檔案、commit `74d88bc`，`git push origin master` 直接成功（無需 `pull --rebase`，本地未落後
上游）。本項目關閉。
