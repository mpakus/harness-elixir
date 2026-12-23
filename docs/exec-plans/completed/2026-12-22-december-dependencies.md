# December dependency and skill review

Started December 22, 2026. Completed December 22, 2026.

## Objective and scope

Refresh the Elixir harness using recent project changes, published security guidance and upstream package skills. Project repositories supply read-only evidence. The template owns version examples and skill guidance, while each application owns its lockfile and deployment.

## Progress

- [x] Identify recent projects and inspect their Mix configuration and release checks.
- [x] Compare the November baseline with stable Hex releases and advisories.
- [x] Check recent lockfile versions and validate both database dependency sets.
- [x] Update the skill, dependency guides and relevant acceptance checks.
- [x] Run harness tests, skill validation and a representative quality gate.

## Decisions and evidence

- Checked the public Hex package versions from five local application locks with an isolated Hex 2.8.0 installation. The inventory covered all 277 Hex entries across the locks. Each inventory returned findings. Application-specific policies, Git dependencies and deployed configurations were outside these checks.
- The earlier Postgrex example was retired for security reasons. Use a dated stable-release table and check each project's supported series and transitive dependencies before resolving changes.
- BOSS tracks acceptance against a specific candidate. Review the final lock after aliases that may change it. Echo Beyond tests distinct browser sessions for two roles. Reseller checks actual decompression limits and upload cleanup. Papereg and Oceanowledge show why CI needs the runtime CPU baseline and packaged tools.
- Reviewed the Sobelow package skill and Backpex usage rules from installed dependencies. Look for guidance that matches the resolved version and verify available tools locally. The new quality alias uses Sobelow 0.20 coverage checks. The generic shell checker retains its compatible invocation for older projects.

## Verification

- Downloaded Elixir 1.20.5 for OTP 28 and verified its published SHA-256. Used OTP 28.5 and Hex 2.8.0 in temporary Mix projects with the documented dependency sets and aliases.
- Both variants passed `mix deps.get --check-locked`, `mix hex.audit` and `mix quality.full`. Each ran three tests covering Phoenix routing, YAML decoding and an Ecto SQL round trip. PostgreSQL used a temporary cluster on a private socket. SQLite used an in-memory database. Credo reported no issues, Sobelow reported complete coverage and Dialyzer reported zero errors.
- With only the SQLite adapter, Oban 2.24.3 emitted an upstream type warning at `lib/oban/repo.ex:230`. Its expected-conflict clauses are conditional on Postgrex or MyXQL being available. The fixture exercised SQL access, not job retries.
- Skill validation, `bash tests/harness-check.sh`, `bash scripts/harness-check.sh full`, local Markdown link checks and `git diff --check` passed. The template intentionally leaves the product profile uninitialized.

## Deployment

The harness changes update instructions and examples only. No migration, environment change or deployment is required. Application upgrades and production exposure verification remain project-specific.
