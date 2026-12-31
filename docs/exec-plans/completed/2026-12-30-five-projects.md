# Five-project harness trial and skill 1.5.0

Completed December 30, 2026 (Chicago).

## Goal

Exercise the shipped harness and skill on the five most recently committed local Phoenix applications. Use the same inputs to verify improvements. Keep private code, credentials, logs and local edits out of the harness.

## Progress

- [x] Select distinct tracked projects by HEAD commit time and map their Mix environments, aliases, CI, test services and package sources.
- [x] Stage isolated snapshots and run the 1.4.0 checks. Separate setup and application failures from harness behavior.
- [x] Reproduce harness gaps with portable regression cases and update the skill.
- [x] Repeat the checks, document coverage and prepare the release.

## Method

Rank distinct local Git repositories declaring Phoenix in a tracked Mix project by the commit time of the checked-out HEAD. Use tracked application files and copied dependency checkouts. Preserve existing project instructions. Four applications have a precommit alias that can reformat code and unlock packages, so the comparison used the harness commands in disposable copies.

Use the project's CI scripts, aliases, installed package rules and test configuration to select the environment. The trial used Elixir 1.19.5, 1.20.3 and 1.20.5 on OTP 28.5. Four projects used a temporary PostgreSQL instance on a private socket and one used disposable SQLite storage. The PostgreSQL copies had local connection overrides. One CI script required an empty database and a seed step. Ten tests in another project failed without the PDF renderer and passed on the same baseline after supplying its executable.

The skill was applied to these workflows manually. These are local runs with copied dependencies. They do not measure model performance, reproduce every hosted CI job or certify a release image.

## Findings and decisions

- **Structure checks.** Version 1.4.0 passed two of five. The other three reported ten matches across six files, all inside ordinary task identifiers. Match the key prefix at a token boundary. Keep scanning application and dependency files, print only paths for matches and fail if the scan itself errors. Version 1.5.0 passed five of five.
- **Guidance.** The same 36 paths appeared in both runs. One package had no corresponding local lock key. Preserve the path on stdout and emit a single diagnostic on stderr so an agent can check for a shared lock, path dependency or stale checkout. This comparison does not establish that the installed version matches the lock.
- **Analysis.** Stopping at the first analyzer failure hid a later scanner result in one application and a successful type check in another. Once tests pass, `full` now completes the configured analysis steps, summarizes failures and preserves the first failure's exit code. `quality` still stops at the first failure.
- **Regression tests.** On the local Bash 3.2, a failed conditional assertion could be followed by a successful command under `set -e`. Explicit failure handling reproduced the old early exit on a synthetic two-analyzer failure before the checker fix. The tests also cover synthetic secret markers, scan errors and missing package keys.

## Verification and rollout

After matching prerequisites, the baseline and candidate each passed 3,397 application tests with one skipped and no failures. The table follows commit recency. The full gate includes the harness scan and the analyzers installed by each project.

| Snapshot | Guides | Passed tests | Full gate 1.4.0 | Full gate 1.5.0 |
| --- | ---: | ---: | --- | --- |
| 1 | 5 | 114 | Passed | Passed |
| 2 | 5 | 996, plus one skip | False marker | Passed |
| 3 | 8 | 440 | False marker and Sobelow | Sobelow failed, Dialyzer ran and passed |
| 4 | 8 | 670 | Passed | Passed with 28 Dialyzer warnings skipped by project configuration |
| 5 | 10 | 1,177 | False marker and Credo | Credo and Sobelow failed, first exit 30 retained |

The two projects without configured analyzers ran through the test stage. The second project's ExUnit suite took 4,089 seconds on the baseline and 4,064 seconds on the candidate. Runs overlapped, so these durations are planning estimates. Its candidate run used the scanner fix before the final analyzer reporting change. The final structure and discovery checks passed across all five copies.

Strict Sobelow scans completed on the three configured projects. Snapshot 3 had 42 findings, snapshot 4 had none under its configuration and snapshot 5 had 46. These are scanner results pending application review. No project rules were relaxed. The updated gate kept failures visible after later checks succeeded.

Bash syntax and regression tests, skill validation, template and nested Mix checks, Markdown links and whitespace checks passed. The nested fixture passed four tests and all three analyzers. Application checkouts and lockfiles were unchanged. Merge the checker and skill together when upgrading an existing installation. No dependency, migration or deployment changes are required.
