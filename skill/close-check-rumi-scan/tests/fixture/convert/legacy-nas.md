# legacy nas item

Check repo: `ssh root@rumi725p.synology.me "cd /home/jenkins/repo && git status --short"` is clean.
Listing: `ssh -p 23231 NAS "ls /home/jenkins/d | grep alpha"` shows it. And `ssh nas "ls /home/jenkins/d | grep beta"` is gone.
Bare: `cat /home/jenkins/d/a.txt`.
Other host: `ssh macmini "ls /home/jenkins/x"`. Process: `ssh nas "ps aux"`. Pipe: `ssh nas "ls /home/jenkins/a | wc -l"`.
