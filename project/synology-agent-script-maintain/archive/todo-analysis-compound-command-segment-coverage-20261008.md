# 待辦：permission-lifecycle 分析改為複合命令逐段判斷涵蓋

## 現象
- `Test-CommandCovered`（`skill/permission-lifecycle/script/lib-analysis.ps1`）以整串命令對 allow rule 做 `-like`，但 Claude Code 實際是把複合命令（`;`、`&&`、`||`、`|`）逐段比對規則。因此 `cd X; foo` 這類命令的 `[NO RULE]` 無法用 `cd` 類規則表達，若硬加寬規則又會讓分析誤判整串已涵蓋。
- 來源：close-check-rumi item b1c6（已封存）。
重驗方式：`grep -n "Split\|segment" skill/permission-lifecycle/script/lib-analysis.ps1` 看 `Test-CommandCovered` 是否已逐段判斷；或用 `Test-CommandCovered -Cmd 'cd /x; foo' -Tool Bash -AllowRules @('Bash(cd /x*)')` 應回傳 `$false`。

## 建議做法
- 以既有 `Split-CommandTokens` 的引號處理為基礎，新增切段函式，所有段都被涵蓋才算涵蓋；補測試（引號內的 `;` 不切、heredoc 內容不切、單段行為不變）。屬 permission-lifecycle 版本升級（minor）。

## 處理結果（2026-10-08，/project-run，Tier 2：只改 permission-lifecycle 的腳本、測試與版本號，不碰治理規範）
- Contract 驗收與 QA 證據：
  1. `Test-CommandCovered` 逐段判斷（`;`、`&&`、`||`、`|`、換行；引號內、heredoc 本體、`2>&1` 不切）— PASS：`tests/self/test-segments.ps1` 11 項全過，含 `Bash(cd /x*)` 不涵蓋 `cd /x; foo`。
  2. 單段命令行為不變 — PASS：既有 test-project-rules 等全過。
  3. 版本與文件 — PASS：SKILL.md v1.19.0 附說明，test-docs 同步。
  4. 全套自測 — run-all 僅剩既有 `test-deploy.ps1` 2 個 FAIL（hook 已註冊／資料目錄有程式檔，與本次無關）。
- 實測影響：重跑 analyze，`cd ...; ...` 與 `ssh ... 'cd ...; ...'` 這類複合命令現在正確維持 `[NO RULE]`（不再被整串萬用字元誤判涵蓋）。
- 發布：agent-space-rumi commit `2ab7aa8`。
