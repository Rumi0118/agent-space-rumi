# 三個 repo 完整備份到 NAS Claude_backup

**狀態**：待辦（2026-12-18 建立）
**來源**：使用者 2026-12-18 原話：「三個 REPO 也要完整備份到 <NAS-SMB>\OldData\Claude_backup」

備份對象：agent-framework、agent-knowledge、agent-space-rumi。備份目的地：<NAS-SMB>\OldData\Claude_backup（實際位址見本機 machine-env/ENV.md）。要決定：備份形式（git bundle 或 bare mirror）、頻率、誰觸發。機器連不上 git.synology.inc，所以只走 SMB 檔案複製。agent-knowledge 的本機歷史已重寫成單一 commit，備份要用 clean 之後的版本。
