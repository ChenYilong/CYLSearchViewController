# PSScriptAnalyzer's default rules (lint/README.md). Run: bash scripts/lint.sh powershell
# Excluded: the rules that already had findings on 2026-12-26 (55 in total).
@{
    ExcludeRules = @(
        'PSAvoidUsingEmptyCatchBlock',
        'PSAvoidUsingPositionalParameters',
        'PSAvoidUsingWriteHost',
        'PSReviewUnusedParameter',
        'PSUseShouldProcessForStateChangingFunctions',
        'PSUseSingularNouns'
    )
}
