# Fixture: every check no longer holds

```reverify
check: test -e world/gone.txt
still-true-if: exit0
# comment lines and blank lines inside a block are ignored

check: grep zzz world/data.txt
still-true-if: nonempty
```
