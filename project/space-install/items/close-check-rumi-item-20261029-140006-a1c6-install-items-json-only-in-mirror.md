# w/install/manifest/install-items.json 只出現在本機鏡像、不在上游

## 現象

本機鏡像工作樹出現 `w/install/manifest/install-items.json`，上游 origin/master 無此檔；來源不明。

來源：2026-10-29 run memory-consolidate-and-merge-project（7c3e）gate-qa 第 5 輪 note。

```reverify
manual: needs human judgment
```

## 建議下一步

查該檔來源（本機安裝流程產物或遺留），決定是否忽略或納入。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`install/manifest/install-items.json` 只出現在本機鏡像、上游沒有，要查是 install 流程產物還是遺留
- 移往：`agent-space-rumi/project/space-install/items/`（檔名不變）
