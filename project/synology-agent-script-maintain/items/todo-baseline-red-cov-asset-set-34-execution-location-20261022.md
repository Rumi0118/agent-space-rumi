---
original_date: 2026-10-22
---

# Baseline red: cov-asset-set-34 (execution-location SKILL.md differs from origin/master)

## 觀察到的現象

run-self-tests.ps1 on project-run at F master before this run (06b15e2, worktree at that commit) gives run=144 green=143 red=1; the red is cov-asset-set-34.ps1: "local execution-location SKILL.md content does not match origin/master -- not in place". It was already red before todo-state-pending-rows-outside-pending-table-20261022 changed anything.

## 機制缺口

A locally modified or unpublished execution-location SKILL.md leaves the test red; it is not clear which side is meant to win.

## 讓問題不再出現的方向

Find the diff between local execution-location SKILL.md and origin/master, publish or revert it, in a separate run. Found by: item todo-state-pending-rows-outside-pending-table-20261022 baseline.

Update (same run, later): after the F publish the red went away on its own. cov-asset-set-34 and cov-asset-set-40 compare against the local clone's `origin/master`, which is the NAS main tree and lags upstream after a `sync-upload-ahead -TempWorktree` publish. `merge-ff -BranchName origin/master` brought the NAS main tree to upstream, a local `git fetch origin master` followed, and the full run was run=154 green=154 red=0. So the cause was the lag, not a content difference. What is left for the separate run: a test that goes red only because the NAS main tree lags upstream is not a defect of the asset under test; decide whether these tests should read upstream (fetch-upstream-ref) instead of the local origin/master.
