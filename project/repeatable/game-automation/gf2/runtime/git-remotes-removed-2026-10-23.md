# git remotes 移除記錄（2026-10-23，使用者要求斷開 git 連線）

還原指令：

    # workflow-backup
    git -C C:/ClaudeCode/workflow-backup remote add origin git@github.com:Rumi0118/claude-code-work.git
    git -C C:/ClaudeCode/workflow-backup remote add nas Z:/Claude-code-work/claude-workflow-backup.git
    git -C C:/ClaudeCode/workflow-backup branch --set-upstream-to=origin/main main
    # 遊戲 repo
    git --git-dir=D:/GitData/game-automation.git remote add origin git@github.com:Rumi0118/game-automation.git
    git --git-dir=D:/GitData/game-automation.git remote add nas Z:/Claude-code-work/claude-game-automation.git
    git --git-dir=D:/GitData/game-automation.git branch --set-upstream-to=origin/main main
