# 2026-10-23 收尾：wiki-ingest 216 份後，agent-knowledge wiki 仍有既有的結構問題待 wiki-lint 處理

## 現象
本日 `/wiki-ingest` 一次整合 216 份來源（最終 commit `b19b6b2`，449 個 summary 頁、449 條 `ingest |` log 行）。整合過程中發現下列問題在 ingest 之前就存在，ingest 不負責修，皆未動：
- `00-SNQ-wiki/index.md` 與 `log.md` 各有一處 `</content></invoke>` 殘留字樣（發生在本日 batch 00 之前）。
- 全 wiki 約 102 個失效 `[[連結]]`。
- 約 65 個舊 summary 頁行尾異常（非 LF／非單一風格）。
- 部分舊 summary 頁逐字複製 raw source 而非摘要。
- `index.md` 有「未標日期」區段；`local-ai-delegate-client` 在 index 有條目但沒有對應頁面。

```reverify
check: nas grep -l /invoke /home/jenkins/agent-knowledge/00-SNQ-wiki/index.md
still-true-if: contains index.md
manual: 失效連結、行尾異常、逐字複製等需 wiki-lint 才能判定
```

## 為什麼 agent 不能直接處理
ingest 的邊界是「不做健康檢查」（SKILL `wiki-ingest` Boundary），修殘留字樣與失效連結屬 `wiki-lint`，且失效連結要逐筆判斷是補頁、改連結還是移除，涉及內容取捨；舊頁行尾與逐字複製的整批改寫也會產生大量 diff，需先由使用者決定範圍。

## 建議下一步
1. 手動觸發 `/wiki-lint`（會寫 `lint` 事件到 `log.md`），先產出問題清單。
2. 先修 `index.md`／`log.md` 的殘留字樣（單行修改，注意 index.md 為 CRLF、log.md 為 LF，發布前用 `git -c core.autocrlf=false diff --numstat` 確認只動該行）。
3. 失效連結與行尾異常依 lint 清單分批處理；詳細踩雷見 wiki inbox 筆記 `session-20261023-095433-wiki-ingest-216-sources-lessons.md`。
