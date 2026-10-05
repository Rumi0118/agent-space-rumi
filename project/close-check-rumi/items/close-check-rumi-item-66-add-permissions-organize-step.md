# item 66：`close-check-rumi.md` 新增「permissions-organize 稽核」為第 6 步，原步驟 6（回報）遞延為第 7 步

來源：使用者本輪請求「幫我把 `/home/jenkins/agent-space-rumi/commands/permissions-organize.md` 加到
`/home/jenkins/agent-space-rumi/commands/close-check-rumi.md` 第六步驟，原本的整理報告往後遞延」，並
指示「把這個加到 `project/close-check-rumi` 然後用 `/project-run` 完成他」。

## 路徑判斷（`project-run` 第 2 節）

- 範圍：單一檔案（`commands/close-check-rumi.md`），插入一個新步驟段落＋調整既有段落編號與開頭
  敘述的步驟計數，不涉及其他委派對象本身的語意變更。
- 是否難以逆轉：否，純文字編輯，git history 可還原。
- 是否影響共享治理檔案：`commands/close-check-rumi.md` 是 `agent-space-rumi` 下的 command 定義檔，
  但本次改動範疇內斂（只調整本檔案內部步驟順序/編號，未更動其委派對象 `/permissions-organize`、
  `/close-session-check`、`/framework-verify`、`/space-verify` 等既有資產本身的語意），不屬於
  「affects shared governance files」定義中列舉的 `agent-framework` 下 SKILL.md/README.md/command
  定義檔或跨專案共用慣例。
- 結論：**輕量路徑、Tier 3**（單一檔案、可用簡單對話決定做法）。

> 備註（關聯 [[close-check-rumi-item-65-close-check-rumi-md-self-modification-edit-blocked]]）：
> 同一檔案先前（item 65）曾因「本 session 正在執行該 command 本身」觸發 auto-mode 分類器的
> Self-Modification 擋下，需使用者一次性授權。本次 session 並未執行 `/close-check-rumi`，理論上
> 不會命中同一擋下條件；若仍被擋下，依使用者本輪明確指示（已指名具體檔案與具體改動內容）視為
> 一次性授權，不再另外詢問。

## Contract

目標：`commands/close-check-rumi.md` 新增一個步驟，內容為執行 `/permissions-organize`，置於現有
第 6 步（回報）之前，使其成為新的第 6 步；原第 6 步（回報）遞延為第 7 步。

驗收標準：
1. 檔案開頭引言段落的步驟計數由「六步」更新為「七步」，且新增對新第 6 步性質（非唯讀）的描述。
2. 新第 6 步標題與內容明確指示執行 `/permissions-organize`，並說明其會寫入 user-wide
   `settings.json`（非唯讀），且本步驟無需等待使用者確認（比照步驟 3/4 固定句型）。
3. 原第 6 步「回報」整段內容（標題與本文）不變地遞延為第 7 步，僅標題編號變動，內文逐字不變
   （已確認本文未內嵌寫死的步驟範圍引用，見 2026-10-06 之前版本的設計說明）。
4. 檔案中步驟 1-5 的內容逐字不變。
5. `project-run` 第 3 節 `check-references.ps1` 對 `commands/close-check-rumi.md` 的關聯掃描
   結果，逐一確認關聯檔案語意仍然成立（無需改動）。

## Plan（Tier 3，對話決定）

- 在步驟 5（待辦分類記錄）與原步驟 6（回報）之間插入新段落 `## 6. permission allow rule 稽核整理`，
  原 `## 6. 回報` 改為 `## 7. 回報`。
- 新段落比照步驟 3/4 的「本 command 執行完使用者即關閉視窗...」固定句型開頭，說明呼叫
  `/permissions-organize`、非唯讀（寫入 settings.json）、無前提條件，並說明其完成回報併入新步驟 7。
- 引言段落（第 7 行）在「步驟 5 無條件執行...記錄成待辦」後，加一句「步驟 6 執行
  `/permissions-organize` 稽核並整理 allow rule，非唯讀」，並把「六步」改為「七步」。
- Contract 與 Plan 合併在同一次提交落地（原因：Tier 3 的 Plan 本就只需在同一份 item 檔案記錄決定，
  不需要獨立文件；在尚未觸碰 `close-check-rumi.md` 前就先把這兩節內容備齊並提交，符合「Contract
  須先於目標檔案異動提交」的硬性順序要求）。

## Execute

（執行後補記：實際落筆的 diff 摘要）

## QA（逐條核對 Contract 驗收標準）

（執行後逐條核對並記錄 PASS/FAIL 證據）
