# Fixture: first check false, second true

```reverify
check: test -e world/gone.txt
still-true-if: exit0
check: ls world
still-true-if: contains present.txt
```
