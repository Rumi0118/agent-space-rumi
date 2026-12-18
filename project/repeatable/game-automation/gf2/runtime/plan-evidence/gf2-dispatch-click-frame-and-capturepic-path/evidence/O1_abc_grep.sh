cd "/d/Dropbox/ImageShare/Dropbox/Game/Sikulix.dota.v1.4/Sikulix-new"
echo '# (a)'
grep -rnF --include=*.py -e 'Detail\\' . | grep -v '/_archived/'
echo '# (a2)'
grep -rnE --include=*.py 'LogPath\)? *\+ *str\(content\)' . | grep -v '/_archived/'
echo '# (b)'
grep -rn --include=*.py 'def CapturePic' . | grep -v '/_archived/'
echo '# (c)'
grep -n 'CapturePic(' Bahamut.sikuli/Bahamut.py Ankulua.sikuli/Ankulua.py
