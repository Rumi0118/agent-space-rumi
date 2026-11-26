# 本機殘留：stmv 暫存目錄與 .trash，以及兩份投影片實際渲染待目視

## 現象

2026-11-27 /close-check-rumi 收尾後仍留在本機的東西：
1. `C:\Users\User\AppData\Local\Temp\stmv\` 下的暫存 clone／工作目錄（`wsp`、`wsp2`、`d4`、`d5`、`d7`、`d11` 等），是發布時為繞過 `git-sync-upload-ahead` 壓成 sync commit 而建立；遞迴刪除指令被 hook 擋下，未清。
2. `C:\ClaudeCode\tmp\.trash\20261127\agent-workspace-junk\`：18 項（delegate `split-c*`、兩個 `node_modules/`、兩個 `package-lock.json`、`ai-collab-project-operation.pptx`）。其中 pptx 若仍需要可搬回。
3. `agent-workspace-maintain` 的兩份投影片（尤其 snq-wiki 第 15 頁「觸發原則」卡片改成 3 點）只由 subagent 產出，尚未有人目視實際渲染。

```reverify
check: ls C:/ClaudeCode/tmp/.trash/20261127
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

stmv 暫存目錄的刪除被 hook 擋下，依規定移到 `.trash` 前需確認沒有其他 session 正在使用（`d7`、`d11` 可能屬並行 session）；投影片渲染是否合意只有目視才知道。

## 建議下一步

1. 確認沒有其他 session 使用後，把 `stmv\*` 與 `.trash\20261127` 以 `archive-move` 處理或移入 `.trash` 後再清。
2. 用 PowerPoint 開兩份 deck 看一遍，snq-wiki 第 15 頁版面問題在原 item 修。
