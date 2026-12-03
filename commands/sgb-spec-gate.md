---
description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
---

# /sgb-spec-gate

Arguments: `<SpecPath> [BaseRef]` (SpecPath defaults to the SPEC in the synology-agent-script-maintain project; BaseRef is the commit the work started from).

0. Read gate: read this command file, the `[[synology-git-backend]]` skill's `SKILL.md` and its `README.md`, then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
1. Load the `synology-git-backend` SKILL and read its `## SPEC gate (/sgb-spec-gate)` section. The yes/no and evidence rules are owned by `[[gate]]`; do not restate them.
2. Run the mechanical check (sgb-1 is its exit code; every MISMATCH line carries the AC number it belongs to):

```
powershell -NoProfile -File "<skill-root>\tests\spec-gate\check-sgb-spec.ps1" -SpecPath "<SpecPath>" -BaseRef <BaseRef> -DeployRoot "<claude-home>"
```

   Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.

3. Answer sgb-2..9 one by one, yes or no, each with an evidence location. A question with no evidence is answered no.
4. Report the full script output and the nine answers. Do not modify the backend, hooks, callers or allow rules from this command.
