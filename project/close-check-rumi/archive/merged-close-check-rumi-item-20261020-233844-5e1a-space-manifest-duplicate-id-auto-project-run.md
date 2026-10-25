# agent-space-rumi 的 install-items.json 有重複 id「auto-project-run」，bootstrap-install 失敗且該 skill 未部署

## 現象
1. 2026-10-20 收尾執行 /space-install：`install/script/bootstrap-install.ps1` 在逐項 check 時以 ParameterBindingException 中止（`deploy-item.ps1` 的 ChildPath 收到 System.Object[]）。
2. 原因（已核對 manifest）：`install/manifest/install-items.json` 內 `auto-project-run` 出現兩次（type skill 與 type command），deploy-item 以 id 查項目取到陣列。
3. 影響：skill `auto-project-run` 未部署（`~/.claude/skills/auto-project-run` 不存在），`~/.claude/commands/auto-project-run.md` 與 repo `commands/auto-project-run.md` 內容不同（本機是舊版）。其餘項目（close-check-rumi-scan、close-check-rumi、offload-plan）本輪已逐項用 deploy-item 手動補齊並 check 為 OK。
4. 重驗方式：`python -c "import json,collections;d=json.load(open(r'agent-space-rumi/install/manifest/install-items.json',encoding='utf-8'));c=collections.Counter(i['id'] for i in d['items']);print([k for k,v in c.items() if v>1])"`，輸出 [] 即現象不成立。

## 為什麼 agent 不能直接處理
改 manifest 的 id 命名（例如 auto-project-run-skill／-command）會影響 bootstrap／verify／deploy-item 與其他機器已有的記錄，屬 agent-space-rumi 的設計決定；本輪規則也是不為了通過檢查自行改基準檔。

## 建議下一步
- 將兩個項目改成唯一 id（如 auto-project-run-skill、auto-project-run-command），並讓 deploy-item.ps1 在 id 重複時明確報錯而非丟型別例外。
- 改完在各機跑 /space-install，確認 skill junction 建立、command 與 repo 內容一致。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261021-023000-e7b2-manifest-duplicate-id-fixed-tool-gap-remains.md](../items/close-check-rumi-item-20261021-023000-e7b2-manifest-duplicate-id-fixed-tool-gap-remains.md)。space manifest auto-project-run 重複 id（已修，工具缺口由本項承接）。
