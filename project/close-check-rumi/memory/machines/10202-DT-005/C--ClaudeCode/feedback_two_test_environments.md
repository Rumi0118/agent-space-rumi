---
name: two-test-environments
description: "SNQ testing has two fully separate environments (subnet, Jenkins host, cameras); never treat Jenkins/camera steps as one environment"
metadata:
  node_type: memory
  type: feedback
  originSessionId: f0f86cbb-a569-4f37-ae6d-5b8d308e3e3c
  modified: 2026-10-22T16:58:44.924Z
---

The test setup is two completely separate environments: different subnets, different Jenkins hosts, different cameras. User (2026-10-23, round-12 /auto-project-run, about todo-solidify-jenkins-build-trigger-poll-20261022): 「你是不是又開始把環境搞混了 這裡有兩套環境」「兩套網段不一樣，jenkins 主機不一樣，攝影機不同台 徹徹底底的是兩套」. My guess that the "two" meant agent-infra NAS vs test env was wrong.

**Why:** Items and my questions mixed a job, token source and Jenkins behaviour from one environment into a single picture; the user had to correct this more than once ("又").

**How to apply:** When an item or question touches Jenkins, cameras, CI hosts or ENV.md, first establish which of the two environments each fact belongs to (from the source records), and say so explicitly; do not offer placement/solidify options until that mapping is written down. Related: [[snq-lab-info]] in the wiki lists lab machines.
