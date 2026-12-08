# token-saving 的 /auto-project-run --run 被收尾中斷，RUNNABLE-COUNT 停在 19

來源：/close-check-rumi 收尾（機器 10202-DT-007，2026-12-08）。歸屬：本專案收尾待辦。

## 現象

本 session 執行 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/token-saving --run`，使用者要求「做到一個段落把內容上傳先中斷這一輪」後改跑收尾。中斷時最後一次 `list_runnable.py` 印出 `RUNNABLE-COUNT 19`，`NEXT: todo-local-queue-skill-version-not-bumped-20261126.md`，另有 18 個可跑 item；token-saving 專案另有 `todo-baseline-red-ts1`、`ts5`、`ts9` 三個基線紅 item 尚未處理，以及一項 wiki-ingest 待裁決（`## 待裁決` 下有未勾選的 `- [ ]` 行）。已完成的部分（local-queue 相關異動）已發布到 agent-workspace。

```reverify
manual: 需對 NAS 上 agent-workspace 的 token-saving 專案重跑 list_runnable.py 才能得知 RUNNABLE-COUNT 是否已歸零，本機沒有 agent-workspace clone
```

## 為什麼 agent 不能直接處理

使用者明確要求中斷這一輪；且 `--run` 的 Stop hook 只在該 session 內生效，收尾 session 不能代為續跑。wiki-ingest 的待裁決項需要使用者價值裁示，agent 不能自行定案。

## 建議下一步

下次開新 session 執行 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/token-saving --run`，從 `NEXT` 指示的 item 繼續跑到 `RUNNABLE-COUNT 0`；基線紅 item（ts1／ts5／ts9）依 project-run 第 13 節 point 5 在該專案處理；wiki-ingest 待裁決項請使用者回答後再續跑。
