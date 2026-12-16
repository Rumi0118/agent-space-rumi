# synology-agent-script SKILL.md 內嵌具體路徑，違反 asset-set 第 4 節

- 建立：2026-11-29（executions-dir-audit-cleanup 的 gate-qa 第 2 輪 note）
- 類型：既有規則違反
- Priority：低

## 現象

`skill/synology-agent-script/SKILL.md` 第 97 行與第 193 行內嵌具體路徑（`C:\ClaudeCode	mp\.trash\...`、`C:/Program Files/Git/home/...`），asset-set 第 4 節要求 SKILL.md 不內嵌具體路徑。這兩處在 executions-audit 改動之前就有，不是該次 run 引入。

## 執行指示

把這兩處改寫成抽象說明（例如「the trash folder under the working directory」、「the Git for Windows home directory」），不改動其他行為；改後版本 bump，並讓釘住版本的自測跟著更新。

## 執行指示

### 2026-12-16

- 目標：把 SKILL.md 內兩行寫死的具體路徑改為抽象描述，升版並更新釘版本的自測。依 asset-set 第 4 節既有規則，不改規則。
- 核心運作文件：`../STATE.md` 範疇段、`../Synology-git-backend-SPEC.md`；item 舊描述與它衝突時以它為準。
- 排序：獨立小項，工作量最小。
