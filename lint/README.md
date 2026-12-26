# Lint

Run `bash scripts/lint.sh <target>`. CI runs the same command (`.github/workflows/lint.yml`).

The method follows [Lint-Rules-Research.md](https://github.com/ChenYilong/CYLDeallocBlockExecutor/blob/master/docs/Lint-Rules-Research.md)
of CYLDeallocBlockExecutor: each platform's own linter for its built-in checks.

## Profile and gate

- **Profile:** the linter's own recommended or default rule set.
- **Gate:** the job fails on a finding that was not there on 2026-12-26. Older findings are recorded in a baseline file, or
  their rule or file is named as an exception in the config. No existing code was rewritten for them.
- **Fix an old finding:** remove its exception, or refresh the baseline with `--update-baseline` (swift, kotlin, javascript).
  Never refresh a baseline to hide a new finding.

## Tools

| Language | Tool | Target | In CI | Findings on 2026-12-26 | How they are kept |
| :-- | :-- | :-- | :-- | --: | :-- |
| Swift | SwiftLint 0.65.1 | `swift` | yes | 1275 | `line_length`, `trailing_comma` off (1078); 197 in `swiftlint-baseline.json` |
| Kotlin | detekt 1.23.8 | `kotlin` | yes | 1801 report lines | `MaxLineLength`, `MagicNumber` off (1664); the rest in `detekt-baseline.xml` |
| JavaScript (mini program, scripts) | ESLint 9.39.5 recommended | `javascript` | yes | 20 errors | `eslint/eslint-suppressions.json` |
| Python | Ruff 0.14.0 | `python` | yes | 18 | per-file exceptions in `ruff.toml` |
| Shell | ShellCheck | `shell` | yes | 7 notes | `disable` comment in the two files |
| YAML, workflows | yamllint 1.37.1 (`relaxed`), actionlint 1.7.12 | `yaml` | yes | 1 error, line lengths | trailing space removed; `line-length` off; actionlint found nothing |
| PowerShell | PSScriptAnalyzer 1.25.0 | `powershell` | yes | 55 | the six rules that fired are excluded |
| ArkTS | DevEco Code Linter | `arkts` | **no** (needs DevEco Studio) | 26 warnings | the one rule that fired is off |
| TypeScript (React Native) | ESLint (`@react-native`), `tsc` | `ci-platforms.sh react-native` | yes (before this) | 7 ESLint warnings, 0 errors | unchanged; errors fail |
| Dart | `flutter analyze` (`flutter_lints`) | `ci-platforms.sh flutter` | yes; the example was added | CI: 13 + 11 infos (plugin, example); Flutter 3.47.9: 2 + 0 | infos do not fail |

No linter: Objective-C (`.m`, `.h`, `.mm`), WXML and WXSS, XML, JSON, string tables, Ruby (podspec).

No repository rule (ast-grep) yet: the research adds one from a real bug, with a sample of the code before the fix.

## SonarCloud

Unchanged. The project already uses the built-in "Sonar way comprehensive" profile for every language and the "Sonar way"
gate (public API, 2026-12-26). Custom profiles and gates need a paid plan, or the OSS plan, on which Sonar's own pages
disagree. Automatic Analysis does not analyze Dart or Objective-C.
