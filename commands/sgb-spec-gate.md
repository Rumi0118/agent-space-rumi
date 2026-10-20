---
description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
---

# /sgb-spec-gate

Arguments: `<SpecPath> [BaseRef]` (SpecPath defaults to the SPEC in the synology-agent-script-maintain project; BaseRef is the commit the work started from).

1. Load the `synology-git-backend` SKILL and read its `## SPEC gate (/sgb-spec-gate)` section. The yes/no and evidence rules are owned by `[[gate]]`; do not restate them.
2. Run the mechanical check (sgb-1 is its exit code; every MISMATCH line carries the AC number it belongs to):

```
powershell -NoProfile -File "<skill-root>\tests\spec-gate\check-sgb-spec.ps1" -SpecPath "<SpecPath>" -BaseRef <BaseRef> -DeployRoot "<claude-home>"
```

3. Answer sgb-2..9 one by one, yes or no, each with an evidence location. A question with no evidence is answered no.
4. Report the full script output and the nine answers. Do not modify the backend, hooks, callers or allow rules from this command.
