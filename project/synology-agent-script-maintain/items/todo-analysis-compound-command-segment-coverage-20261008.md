# 待辦：permission-lifecycle 分析改為複合命令逐段判斷涵蓋

## 現象
- `Test-CommandCovered`（`skill/permission-lifecycle/script/lib-analysis.ps1`）以整串命令對 allow rule 做 `-like`，但 Claude Code 實際是把複合命令（`;`、`&&`、`||`、`|`）逐段比對規則。因此 `cd X; foo` 這類命令的 `[NO RULE]` 無法用 `cd` 類規則表達，若硬加寬規則又會讓分析誤判整串已涵蓋。
- 來源：close-check-rumi item b1c6（已封存）。
重驗方式：`grep -n "Split\|segment" skill/permission-lifecycle/script/lib-analysis.ps1` 看 `Test-CommandCovered` 是否已逐段判斷；或用 `Test-CommandCovered -Cmd 'cd /x; foo' -Tool Bash -AllowRules @('Bash(cd /x*)')` 應回傳 `$false`。

## 建議做法
- 以既有 `Split-CommandTokens` 的引號處理為基礎，新增切段函式，所有段都被涵蓋才算涵蓋；補測試（引號內的 `;` 不切、heredoc 內容不切、單段行為不變）。屬 permission-lifecycle 版本升級（minor）。
