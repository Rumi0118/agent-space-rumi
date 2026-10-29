# w/install/manifest/install-items.json 只出現在本機鏡像、不在上游

## 現象

本機鏡像工作樹出現 `w/install/manifest/install-items.json`，上游 origin/master 無此檔；來源不明。

來源：2026-10-29 run memory-consolidate-and-merge-project（7c3e）gate-qa 第 5 輪 note。

```reverify
manual: needs human judgment
```

## 建議下一步

查該檔來源（本機安裝流程產物或遺留），決定是否忽略或納入。
