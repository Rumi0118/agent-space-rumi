---
name: reference-synocam-test-env
description: rumi725p Jenkins CI master 共用 SSH 連線、三產品目錄結構、SSH/SCP 操作限制；專案專屬環境資訊（主機 IP/攝影機/測項路徑）一律見各專案 runtime/ENV.md
metadata: 
  type: reference
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
  modified: 2026-10-02T04:25:25.282Z
---

**2026-09-03 教訓**：本檔案先前混雜了「跨專案通用的 Jenkins 共用機資訊」與「單一專案（synocam-web-ui-autotest）的主機/攝影機 IP 表」，導致除錯 `synocam-release-test`（DC400）時誤把 synocam-web-ui-autotest 的 SS 主機（RS820+ 10.17.158.230）當成 DC400 對應主機探測，結果全部無效。**專案專屬事實（IP/帳密/測項路徑）已搬到對應專案的 `runtime/ENV.md`，本檔只留通用共用機資訊。**

- synocam-web-ui-autotest 的主機/攝影機表、SynoCI 路徑、專案結構 → 已搬到 `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/ENV.md`（2026-10-02 更新：claude-skills 退役，路徑從 `02-project/repeatable/synocam/...` 改為 `agent-workspace/synocam/...`，已直接驗證）
- synocam-release-test（DC400）的主機/攝影機/git remotes → 見 `/home/jenkins/agent-workspace/synocam/synocam-release-test/runtime/ENV.md`（同上路徑模板推論，**尚未逐一驗證**，動手前先 ls 現查）

（2026-09-19 修正：`02-project/programs/` 於 2026-09-03 已廢除，正確結構為 `02-project/repeatable/<bucket>/<name>/`，synocam 相關專案的 bucket 是 `synocam`。）

**How to apply**：需要任何專案的主機/IP/帳密/測項路徑時，先讀該專案自己的 `runtime/ENV.md`，不要用本檔或印象假設。若不確定某台機器屬於哪個專案，先讀 `synocam_conf.py` 裡 `additional_info_dict['ds']` 的實際關聯，不要憑記憶推測。

---

## Jenkins 測試機（共用，三產品共用同一台）

此機器為共用 Jenkins CI master，同時服務三個產品：

| 目錄 | 產品 | skill 分類 |
|------|------|-----------|
| `/home/jenkins/DSM` | DSM / NAS 自動測試 | `skills/ds/` |
| `/home/jenkins/SRM` | SRM / 路由器自動測試 | `skills/srm/` |
| `/home/jenkins/SynoCam` | 攝影機 WebUI 自動測試 | `skills/synocam/` |

其他目錄：`JenkinsScripts`、`lab-info`、`syno-test-ci-config`、`claude-skills`

---

## 三產品共用目錄結構

每個產品目錄結構相同：

```
<Product>/
  SynoCI/SynoCI          ← 執行檔
  CIENVS/logs/latest/    ← log 輸出
  source/
    python-<product>deploy    ← deploy 層函式庫
    python-<product>webapi    ← webapi 層函式庫
    <project>/SynoTest/       ← 測試專案
```

各產品對應：

| 產品 | deploy lib | webapi lib | 測試專案目錄 |
|------|-----------|-----------|------------|
| DSM | `python-synodeploy` | `python-synowebapi` | `DNS_server_for_DSM/SynoTest/` |
| SRM | `python-synosrmdeploy` | `python-synosrmwebapi` | `SRM_nano_upgrade/SynoTest/` |
| SynoCam | `python-synocamlib` | `python-synowebapi` | `synocam-web-ui-autotest/SynoTest/` |

SRM_nano_upgrade/SynoTest/ 內另有 `upgrade_test/` 子目錄（DSM/SynoCam 沒有）。

## Jenkins SSH 連線

```
ssh -p 23231 -i ~/.ssh/id_ed25519 root@rumi725p.synology.me
```

- Port：23231
- 帳號：root
- DDNS：rumi725p.synology.me
- 金鑰：~/.ssh/id_ed25519

scp allow list 規則（settings.json）：
```
"Bash(scp -P 23231 -i ~/.ssh/id_ed25519 *)"
```

---

## SSH/SCP 操作限制

**允許規則**：SSH 與 SCP 到 Jenkins 已在 `~/.claude/settings.json` 設為自動允許：
```json
{"permissions": {"allow": ["Bash(ssh -p 23231 -i ~/.ssh/id_ed25519 root@rumi725p.synology.me*)"]}}
```

**從測試專案 SSH 到 DS 執行指令：**

使用 `self.cam.svs.ds_ssh_exec_cmd()`（python-synocamlib CamSVSDeploy），底層為 SSHClient（paramiko）：

```python
ret = self.cam.svs.ds_ssh_exec_cmd(
    'curl -sk https://<ds_ip>/syno-api/... --max-time 5',
    is_check_return_code=False,   # 不 raise，由測項自行判斷 return_code
    is_change_root=False,          # 不修改 DS sshd 設定
    timeout=15,
)
# ret = {'return_code': int, 'stdout_result': list[str], 'stderr_result': list[str]}
''.join(ret['stdout_result']).strip()
```

> **舊 SSH_ASKPASS 方式已廢棄**（依賴 subprocess + temp script，hardcode 密碼）。現在改用 `ds_ssh_exec_cmd`，帳密從 DS object（`ds.usr`/`ds.pwd`）取得，不 hardcode。

---

**⚠️ SSH quoted argument 裡不放 `#` 註解**：`\n` 後接 `#` 會被 hook 判斷為隱藏參數而跳出警告。需要多個指令時用 `;` 串接，或把邏輯寫進 script 再 scp 上去執行。

```bash
# 錯誤：quoted argument 裡有 # 註解
ssh ... "
  # 這是註解   ← 會觸發 hook 警告
  which expect
"

# 正確：用分號串接，或改用 script 檔
ssh ... "which expect 2>/dev/null; python3 -c 'import pexpect' 2>/dev/null"
```

**⚠️ SSH quoted argument 裡不放含 backtick 的 markdown/heredoc**：本機 bash 會在送出前先處理 backtick，導致多行文件內容被截斷損壞。正確做法：內容寫本機檔 → `scp` 上去 → 遠端用 `cat`/`mv` 組裝，不要把 markdown 內容直接內嵌在 quoted SSH 參數裡。

---

## claude-skills 路徑【已退役，2026-10-02】

**使用者已刪除本機 claude-skills clone，改用新四庫架構**：`/home/jenkins/agent-framework`、
`agent-knowledge`、`agent-workspace`、`agent-space-rumi`。Jenkins host 上原本的
`/home/jenkins/claude-skills` 已確認清空至只剩 `.git`/`.gitignore`。下方「2026-09-17 遷移」「2026-09-22
實測推翻」那整段 GitLab origin 歸屬爭議已經**完全失去現實意義**——repo 本身都空了，爭論它該指向
`rumilu/claude-skills.git` 還是 `snq/agent-workspace.git` 已經沒有意義，保留原文僅供歷史對照。

**專案內容現在的位置**：原本 `02-project/repeatable/<bucket>/<name>/` 這套結構，已確認搬到新
`agent-workspace` repo 下，**拿掉了 `02-project/repeatable/` 這層前綴**，直接扁平化成
`/home/jenkins/agent-workspace/<bucket>/<name>/`（例：synocam-web-ui-autotest 確認在
`/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/`）。bucket 分類本身（`synocam`、
`srm`、`ds` 等）延續沒變，只是 repo 根從 `claude-skills` 換成 `agent-workspace`，且少了
`02-project/repeatable/` 這段路徑。**只直接驗證過 synocam bucket**，其他 bucket（`srm`、`ds` 等）
理論上同構但尚未逐一 SSH 核對，動手前仍建議 `ls`/`find` 現查一次，不要照抄本段路徑模板就假設一定對。

個人 LLM wiki（`00-SNQ-wiki`）確認目前位置是 `agent-workspace/00-SNQ-wiki/`（還沒遷移進
`agent-knowledge`——`agent-knowledge` repo 目前幾乎是空的，只有 README + inbox，wiki 遷入要等它自己
的知識目錄結構先生成，見各 repo 自己的 README.md）。

全域根目錄 `TODO.md` 已不存在、也沒有在新架構找到對應物，詳見 [[reference-todo-sync-target]]。

`synology-git-backend` 工具本身的本機/遠端安裝路徑也已搬動（遠端現在在 `agent-space-rumi` 而非
claude-skills），見 [[reference-synology-git-backend-tool]]。

**下方「2026-09-17 上游遷移」「2026-09-22 實測」內容維持原文，純歷史對照，不再代表現況：**

| 項目 | 值（舊，已失效） |
|------|-----|
| Jenkins 上的 repo 路徑 | `/home/jenkins/claude-skills`（現已清空） |
| Git remote | `git@git.synology.inc:snq/agent-workspace.git`（branch `Rumi`） |
| 本機 skill 路徑 | `C:\Users\Synology\.claude\agents\` |

**2026-09-17 上游遷移（宣稱，與 2026-09-22 實測不符，待查）**：曾記錄 claude-skills 真上游已從 `git@git.synology.inc:rumilu/claude-skills.git` 單向完整搬遷至 `git@git.synology.inc:snq/agent-workspace.git` 的 `Rumi` branch。**2026-09-22 實測推翻**：直接 SSH 進 `/home/jenkins/claude-skills` 執行 `git remote -v`，`origin` 仍是 `git@git.synology.inc:rumilu/claude-skills.git`（fetch/push 皆同），且 `synology-git-backend.ps1 -Action publish` 當天實際 push 成功、`git log` 可見同一天稍早已有其他 commit（`7d8b8234`）落在這個 origin 上、`master` 正確 track `origin/master`。故「已遷移、rumilu/claude-skills 不再更新」這個宣稱目前與實機狀態不符——可能是遷移從未真正在這台機器上完成、或後續被還原，尚未查證原因。**How to apply**：在查清楚前，不要假設 `git.synology.inc:snq/agent-workspace.git` 才是唯一真上游；直接對 `/home/jenkins/claude-skills` 跑 `git remote -v` 確認即可，不要憑本筆記錄猜。
