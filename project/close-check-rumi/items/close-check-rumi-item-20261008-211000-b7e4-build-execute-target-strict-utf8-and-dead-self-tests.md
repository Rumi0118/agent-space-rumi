# build-execute-target.ps1 無效 UTF-8 靜默換字與 tests/self 兩個死測試

## 現象
1. `agent-framework/skills/execute-division/script/build-execute-target.ps1` 的 `ConvertFrom-Utf8Bytes` 使用 `UTF8Encoding($false)`（不拋例外），無效 UTF-8 位元組（例如 CP950 位元組當 UTF-8 傳入）被靜默換成 U+FFFD；若落在 JSON 字串欄位內，JSON 仍有效，亂碼會寫進 execute-target。（本 session 的 `done-build-execute-target-stdin-cjk-garbled-20261007` QA 中 qa-coverage-verifier 提出 M-2，不屬該 Contract，未修。）
2. `agent-framework/skills/execute-division/tests/self/finalize-diff.ps1:2`、`snapshot-emit.ps1:2` 寫死 `C:\Users\User\.claude\skills\...\build-execute-target.ps1`（本機不存在），改動前後皆失敗，致 finalize／snapshot 路徑無自動化回歸覆蓋（M-1，既有缺陷）。
3. 次要：`-PayloadFile` 指到目錄時錯誤訊息為 "does not exist"，不精確；`-PayloadFile` 排 param 第一位（repo 內呼叫皆具名）。
- 重驗方式：`grep -n "UTF8Encoding" agent-framework/skills/execute-division/script/build-execute-target.ps1`（仍為 `$false` 單參數即成立）；`grep -n "C:.Users.User" agent-framework/skills/execute-division/tests/self/*.ps1`。

## 為什麼 agent 不能直接處理
兩者皆動 execute-division（governed asset，shared governance file），須走 /asset-set + /execute-division 治理流程；且嚴格解碼會改變 fail-closed 行為（新增拒絕條件），是否採用屬使用者裁示。

## 建議下一步
1. 開 Tier 1 project-run：build-execute-target 改 `UTF8Encoding($false,$true)`，無效位元組 `Fail` exit 2，補回歸案例（RED→GREEN）。
2. 另開項目把 tests/self 兩個檔的寫死路徑改為 `$PSScriptRoot` 相對，並確認 finalize/snapshot 回歸能實際跑。
3. 相關：[[done-build-execute-target-stdin-cjk-garbled-20261007]]。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: local path not portable
```
