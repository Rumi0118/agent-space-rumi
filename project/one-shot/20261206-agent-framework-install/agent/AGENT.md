# AGENT — 進入點與紅線

目標：把 agent-framework 與 agent-space-rumi 裝到本機 `~/.claude/`，並把過程遇到的衝突與解法留成記錄，讓使用者能回傳給 agent-framework 維護端改進（requirements-raw 第二則 1、2）。

先讀：`runtime/RESUME.md` → `agent/PROJECT.md`。

紅線（皆出自 requirements-raw 或既有 memory）
1. 一般問題自己處理；需要使用者裁決的才問，用口語化 AskUserQuestion（第二則 4；memory use-ask-tool）。
2. 處理方案與提問在送出前都要過 `/initiative`、`/simply-check`（第二則 3 與結尾提醒）。
3. 使用者回答前不部署（第一則「先不要動手」、第二則 4「需要裁決的…問我」）。
4. 回答問題不等於授權動手。要等使用者明說「動手／部署」才改 `~/.claude`；計劃先整理成 PROJECT.md F 區單一文件。（使用者 2026-12-06：「問完還沒有要部署／沒有要動作／現在還在規劃」「動手怎麼會完整…先整理好 不要動手」）
5. 不動 workflow-backup 內其他 session 的未提交檔案（memory git-shared-index-concurrency）；commit 一律 pathspec、不 push（memory commit-is-backup）。
