# backend 的 list/grep/find 只在 NAS 主工作樹與上游同步時才等於上游，且沒有全庫上游 grep

## 現象

synology-git-backend 的 `list`/`grep`/`find` 讀 NAS 主工作樹，落後上游時不是上游內容；目前只有 `read -Ref` 可讀上游單檔，沒有對 `origin/master` 全庫 grep 的動作，需先用 `nas-rev-sync` 確認同步。

來源：2026-10-29 run memory-consolidate-and-merge-project（7c3e）gate-qa 第 5 輪 note。

```reverify
manual: needs human judgment
```

## 建議下一步

評估為 backend 加 `-Ref` 版 grep/find（或在文件明寫先跑 nas-rev-sync）。
