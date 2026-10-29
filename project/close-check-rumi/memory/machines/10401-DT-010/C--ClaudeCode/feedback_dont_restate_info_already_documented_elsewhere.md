---
name: feedback-dont-restate-info-already-documented-elsewhere
description: 寫 wiki/記憶條目時，已有其他地方（工具自身 help/error 訊息、既有另一則記憶）記載的內容不要重複貼述
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f93060dd-0d5d-4902-8e81-d434eee00985
  modified: 2026-09-11T18:36:40.705Z
---

寫 wiki 條目或 MEMORY 時，若某個細節已經在別處有權威來源（例如工具自己的 `-LocalFile` 錯誤訊息、header comment，或另一則已存在的 feedback/reference memory），不要在新條目裡把那段細節重新展開講一遍——只需要點名該來源或留一句話帶過即可。

**Why**：2026-09-12 修 `intent-4-default-archive-per-taxonomy` 這條 wiki 記憶時，第一版把 `archive-plan` 工具本身已經有的行為說明（`-LocalFile` 吃本機路徑、tar+上傳+刪本機檔的完整流程）整段重新展開，還把「read baseline 慣例」這個已存在的另一則記憶內容也複製一份進來，被使用者指出「寫太複雜了，規則裡本來就有寫的內容就不用重複敘述」。精簡後只留下**先前條目真正缺的資訊**（verb 名稱、以及「不會自動 remove 原始檔／不自動 commit」這個沒被記載過的邊界），其餘全部刪掉，篇幅少了近一半。

**How to apply**：寫新 wiki 條目／記憶前，先問「這段內容其他地方是不是已經講過」——工具自身的錯誤訊息／註解、既有 `[[slug]]` 連結指向的記憶或文件都算數。只寫「先前來源沒講、會導致誤用」的增量資訊，不要把找到的所有相關細節照單全收貼進去。跟 [[feedback_synology_git_backend_read_localfile_baseline]] 這類已存在的獨立記憶重疊時，用連結指過去，不要複製內容。
