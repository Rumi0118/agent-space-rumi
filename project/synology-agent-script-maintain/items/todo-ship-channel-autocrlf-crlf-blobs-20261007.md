# todo：上傳通道會把 CRLF 工作副本整檔送上 NAS

來源：2026-10-07 `/project-run`。與既有 `todo-agent-space-rumi-local-clone-autocrlf-noise-20261002` 同源，這次是造成實際整檔改寫的實例。

## 現象

本機 clone `core.autocrlf=true`，編輯後的檔案是 CRLF；原樣 scp 上 NAS 不做換行轉換，commit fbc01ea 因此把 ps1、SKILL.md、USER-PROMPT.md 整檔改成 CRLF（約 4300 行差異），d79f318 才還原。

## 為什麼 agent 不能直接處理

怎麼修（上傳通道加換行檢查、clone 設 `autocrlf=false`、加 `.gitattributes`）影響所有使用者的共用流程，需使用者決定；通道腳本屬治理資產。

## 建議下一步

1. 合併處理或交叉引用 `todo-agent-space-rumi-local-clone-autocrlf-noise-20261002`。
2. 提出三個修法選項請使用者裁示。
