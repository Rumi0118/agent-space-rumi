# 2026-10-25 收尾封存的 ClaudeCode 散檔與 tsrun 暫存的存放位置（資訊）

## 現象
- Intent 4 清理時，用 `synology-agent-script` 的 `archive-move`（壓縮→搬到 snoopy 分享→SHA256 核對→才清本機）封存了兩批：`claude-root-strays-20261025.zip`（`~/.claude` 根目錄 47 個散檔）與 `tsrun.zip`（`C:\ClaudeCode\work\tsrun` 工作暫存區），都在 `\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\`。
- 另有先前 `ak-wip` 垃圾，已移到 `C:\ClaudeCode\tmp\.trash\20261025\ak-wip\`（尚未清）。

```reverify
manual: archive is on a network share and local trash path, no portable mechanical check
```

## 為什麼 agent 不能直接處理
- 這批屬「封存後才刪」的殘留，是否永久丟棄（超過保留期）是使用者的取捨；`.trash` 清除前也需確認沒有其他 session 依賴。

## 建議下一步
- 一段時間後（例如 30 天）確認沒人需要，再清 `.trash\20261025` 與分享上的 zip；需要還原就解壓回原路徑。
