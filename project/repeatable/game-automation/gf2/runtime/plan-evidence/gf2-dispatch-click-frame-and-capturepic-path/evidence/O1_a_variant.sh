cd "/d/Dropbox/ImageShare/Dropbox/Game/Sikulix.dota.v1.4/Sikulix-new"
echo '# (a) variant: single backslash pattern (Detail followed by one literal backslash)'
grep -rnF --include=*.py -e 'Detail\' . | grep -v '/_archived/'
echo '# (a) variant 2: ERE, matches Detail then one-or-more backslashes'
grep -rnE --include=*.py 'Detail\\+' . | grep -v '/_archived/'
