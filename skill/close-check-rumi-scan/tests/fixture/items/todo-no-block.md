# Fixture: no reverify block

Reverify: run the thing by hand (free text, old style).

A decoy block that is not a reverify block must never be executed:

```bash
check: touch world/decoy-ran.txt
still-true-if: exit0
```
