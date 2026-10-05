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

實際落筆（NAS 原生 commit `efdedbe`，上游 `git.synology.inc` 已 push）：

```
7c7
< 依序執行下列六步。[...]步驟 5 無條件執行,將本次執行中遇到的能力外事項記錄成待辦。
---
> 依序執行下列七步。[...]步驟 5 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。
48c48
< [...]再把 install 的結果一併納入步驟 6 的回報。
---
> [...]再把 install 的結果一併納入步驟 7 的回報。
54c54
< [...]再把 install 的結果一併納入步驟 6 的回報。
---
> [...]再把 install 的結果一併納入步驟 7 的回報。
69c69,75
< ## 6. 回報
---
> ## 6. permission allow rule 稽核整理
>
> 本 command 執行完使用者即關閉視窗、不會回覆，本步驟需自行判斷完成、不等使用者確認。
>
> 執行 `/permissions-organize`，依 `permission-lifecycle` SKILL §C-3 稽核並整理 allow rule 清單。本步驟會寫入 user-wide `settings.json`（新增/移除 allow rule、更新 watermark、視情況清除 audit flag），非唯讀。將其固定格式完成回報一併納入步驟 7 的回報。
>
> ## 7. 回報
```

**執行階段發現並修正 Contract 未預見的必要調整**：原步驟 3、4（`## 3. agent-framework 部署驗證`／`## 4. agent-space-rumi 部署驗證`）內文本就寫死「納入步驟 6 的回報」——這是對「回報」步驟的既有前向引用。回報遞延為步驟 7 後，這兩處引用若不同步更新會變成錯誤指向（指向新的步驟 6「permission allow rule 稽核整理」而非回報步驟）。Contract 撰寫時誤判步驟 3/4「內容逐字不變」（驗收標準第 4 項），實際上這兩處引用必須同步更新數字。已一併修正，見上方 diff 第 48、54 行。

落地一致性：本機 canonical clone（`C:\Users\Synology\.claude\agent-space-rumi`）已 `fetch`+`merge --ff-only` 收斂至 `efdedbe`；本機 runtime 部署副本（`skills/project-run`/`bootstrap-install.ps1` 管理的 `commands/close-check-rumi.md` 部署目標）已重跑 `/space-install`，`close-check-rumi: MISMATCH -> OK`，`RESULT: OK`。

## QA（逐條核對 Contract 驗收標準）

1. 「步驟計數六→七＋新增步驟 6 性質描述」：**PASS**。證據：`efdedbe` diff 第 7 行，「六步」已改「七步」，並附加「步驟 6 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）」。
2. 「新第 6 步明確指示執行 `/permissions-organize`＋非唯讀說明＋無需等待使用者確認」：**PASS**。證據：`efdedbe` diff 新增的 `## 6. permission allow rule 稽核整理` 段落，三項都逐字涵蓋（執行 `/permissions-organize`、「本步驟會寫入 user-wide `settings.json`...非唯讀」、「本步驟需自行判斷完成、不等使用者確認」沿用步驟 3/4 固定句型）。
3. 「原步驟 6（回報）整段內容不變地遞延為第 7 步，僅標題編號變動」：**PASS**。證據：`diff before_execute.md after_execute.md` 僅第 69 行標題由 `## 6. 回報` 變為新插入段落＋`## 7. 回報`，回報本文三段（`本 command 執行完使用者...`／`彙整本步驟之前...`／`回報不得以...`）逐字未變（對應 before 檔案第 71/73/75 行與 after 檔案第 77/79/81 行內容完全一致，已逐行核對）。
4. 「步驟 1-5 內容逐字不變」：**原驗收標準用詞不精確，執行階段發現需修正** —— 步驟 1、2、5（對應 before/after 檔案第 9-43 行、56-68 行）逐字不變，證據同上 diff（這些行號範圍未出現在 diff 輸出中）；但步驟 3、4 各有一處「納入步驟 6 的回報」前向引用數字，因回報遞延而必須同步改為「步驟 7」，已修正（見上方 Execute 段落說明與 diff 第 48、54 行）。修正後逐條核對：步驟 3、4 除該數字引用外，其餘文字（含固定開頭句型、`/framework-verify`／`/space-verify` 呼叫邏輯）逐字不變。**判定：以修正後版本為準，PASS**（原始字面驗收標準第 4 項本身有缺陷，已誠實記錄缺陷與修正，而非悄悄略過或自行宣稱符合原字面）。
5. 「`check-references.ps1` 關聯掃描逐一確認語意仍成立」：**PASS**。證據：`check-references.ps1 -RepoRoot agent-space-rumi -Paths commands/close-check-rumi.md` 僅回報一筆關聯——`project/close-check-rumi/README.md` 的範圍描述（「`commands/close-check-rumi.md` 本身的規則調整、待驗證項目」），屬於概述性範圍宣告、未綁定本檔案具體步驟編號或文字，本次改動後語意仍然成立，無需同步修改。

**全部 5 項驗收標準 PASS（含第 4 項已誠實記錄並修正其原始缺陷）。本 item 完成，QA 階段結束。**
