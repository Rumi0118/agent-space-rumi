# close-check-rumi-item-20261008-132200-c9d4：`/space-install` 文件寫的 permission-lifecycle-clean.ps1 路徑在本機不存在

## 現象

2026-10-08 `/close-check-rumi` 步驟 4 執行 `/space-install` 的授權規則步驟時，command 寫的路徑 `~/.claude/hooks/permission-lifecycle/permission-lifecycle-clean.ps1` 不存在（`No such file`）。實際位置是 `~/.claude/hooks/permission-lifecycle/script/permission-lifecycle-clean.ps1`（多一層 `script/`）。本次改用實際路徑成功補上兩條 `synology-git-backend.ps1` allow rule（規則數 47→49）。

## 為什麼 agent 不能直接處理

`space-install` 是 agent-space-rumi 部署出去的 command（來源在該 repo `install/` 或 `command/` 底下），屬共享治理檔案；修改它需要使用者授權，且需確認其他機器的 hook 安裝路徑是否同樣有 `script/` 這一層，否則會把另一台機器改壞。

## 建議下一步

先確認其他機器上 `hooks/permission-lifecycle/` 是否也有 `script/` 子層；若是，把 `space-install` command（及同樣寫法的 `framework-install` 等）的路徑更正為 `script/` 版本，或讓指令容錯兩種路徑。
