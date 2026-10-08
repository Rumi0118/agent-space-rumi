# b1.0: content that existed only in the stale root copies survived the merge.
. "$PSScriptRoot\_common.ps1"
$pre = Get-Content "$script:SkillDir\hooks\hook-pretooluse-block.ps1" -Raw
Assert-True ($pre -match 'git-clean-gitignored-only') 'git clean -X whitelist present in pretooluse hook'
$lib = Get-Content "$script:SkillDir\script\lib-analysis.ps1" -Raw
Assert-True ($lib -match '\[string\[\]\]\$Rules') 'Get-RuleConsolidation -Rules parameter present'
$cl = Get-Content "$script:SkillDir\script\permission-lifecycle-clean.ps1" -Raw
Assert-True ($cl -match 'clean-project-rules') 'clean-project-rules action present'
Exit-Result
