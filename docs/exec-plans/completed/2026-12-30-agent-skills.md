# Elixir coding agent review and skill 1.4.0

Completed December 30, 2026 (Chicago).

## Scope and method

Find reusable skills and instruction harnesses that help coding agents work on Elixir and Phoenix projects. Rank qualifying repositories by stars, then check the implementation at the linked revision before adopting any practice.

On December 31, 2026 UTC, 14 [GitHub repository searches](https://api.github.com/search/repositories?q=elixir%20skills%20archived%3Afalse%20fork%3Afalse%20is%3Apublic&sort=stars&order=desc&per_page=50) returned 336 distinct repositories. Each query included `archived:false fork:false is:public` and took up to 50 results in descending star order. The search terms were `elixir skills`, `elixir skill`, `elixir claude`, `elixir harness`, `phoenix elixir agent`, `elixir coding agents`, `language:Elixir skills`, `language:Elixir coding agents`, `phoenix skills`, `elixir AGENTS.md`, `language:Elixir "LLM" rules`, `language:Elixir "Claude Code"`, `language:Elixir "agent skills"`, `elixir phoenix rules`. All pages ended below the fifth qualifying project's star count.

These are the top five found within that search. Metadata searches can miss skills embedded in broader collections. We included tools that distribute or generate Elixir-specific agent instructions, including UsageRules. We excluded general agent platforms, application SDKs, coding clients and standalone MCP servers such as [Tidewave Phoenix](https://github.com/tidewave-ai/tidewave_phoenix/blob/f7cded19f725fc2376adff25fb3dec574c89364e/README.md#L3). Stars and forks measure popularity. We reviewed the sources without installing the plugins or executing their hooks.

## Findings

| Rank | Repository | Stars | Forks | Evidence |
| ---: | --- | ---: | ---: | --- |
| 1 | [oliver-kriska/claude-elixir-phoenix](https://github.com/oliver-kriska/claude-elixir-phoenix/blob/5f8e9cf1eb3a51bd7d4728b27a1ea09a6016d99f/README.md) | 584 | 47 | The [verification skill](https://github.com/oliver-kriska/claude-elixir-phoenix/blob/5f8e9cf1eb3a51bd7d4728b27a1ea09a6016d99f/plugins/elixir-phoenix/skills/verify/SKILL.md#L20) discovers project runners. The [review skill](https://github.com/oliver-kriska/claude-elixir-phoenix/blob/5f8e9cf1eb3a51bd7d4728b27a1ea09a6016d99f/plugins/elixir-phoenix/skills/review/SKILL.md#L46) tracks the comparison base and requirements. |
| 2 | [ash-project/usage_rules](https://github.com/ash-project/usage_rules/blob/d4b001f6857f8ba9cac67efcd749c07a9e4f7cf9/README.md) | 228 | 41 | The [sync task](https://github.com/ash-project/usage_rules/blob/d4b001f6857f8ba9cac67efcd749c07a9e4f7cf9/lib/mix/tasks/usage_rules.sync.ex#L267) recognizes topic guides and package skills. Its [check mode](https://github.com/ash-project/usage_rules/blob/d4b001f6857f8ba9cac67efcd749c07a9e4f7cf9/lib/mix/tasks/usage_rules.sync.ex#L43) detects stale generated instructions. |
| 3 | [georgeguimaraes/elixir-agent-tools](https://github.com/georgeguimaraes/elixir-agent-tools/blob/e944fed864979db53f119ebb2e7ea63080fa7635/README.md) | 193 | 15 | The [evaluation suite](https://github.com/georgeguimaraes/elixir-agent-tools/blob/e944fed864979db53f119ebb2e7ea63080fa7635/test/skill-evals/README.md#L13) checks that a starting implementation fails and the reference passes before comparing results. |
| 4 | [bradleygolden/claude-marketplace-elixir](https://github.com/bradleygolden/claude-marketplace-elixir/blob/624d46be6c7a73ffb4e0def9a6455001ad0426df/README.md) | 177 | 5 | The [rules skill](https://github.com/bradleygolden/claude-marketplace-elixir/blob/624d46be6c7a73ffb4e0def9a6455001ad0426df/plugins/core/skills/usage-rules/SKILL.md#L51) checks installed dependencies. The [documentation skill](https://github.com/bradleygolden/claude-marketplace-elixir/blob/624d46be6c7a73ffb4e0def9a6455001ad0426df/plugins/core/skills/hex-docs-search/SKILL.md#L104) checks the locked version before looking up a release. |
| 5 | [maxim-ist/elixir-architect](https://github.com/maxim-ist/elixir-architect/blob/d66942e889db32ec2dbda9f6ccd82a9cc95fe737/README.md) | 145 | 19 | The [architecture skill](https://github.com/maxim-ist/elixir-architect/blob/d66942e889db32ec2dbda9f6ccd82a9cc95fe737/skills/elixir-architect/SKILL.md#L173) pairs concrete rules with reasons and includes a [review checklist](https://github.com/maxim-ist/elixir-architect/blob/d66942e889db32ec2dbda9f6ccd82a9cc95fe737/skills/elixir-architect/SKILL.md#L261). |

## Decisions

- **Choose checks from the project.** The skill inspects aliases, preferred environments and configured runners before deciding which checks are missing. Compare changes with requirements and existing failures. Keep failed composite checks visible.
- **Find instructions for the installed release.** The new `guidance` command lists package files without evaluating Mix or loading their contents. The [engineering guide](../../ENGINEERING.md#package-guidance) covers shared directories, version checks and optional UsageRules synchronization. No hooks or additional packages are required.
- **Test the rule.** The [decision template](../../decisions/TEMPLATE.md#verification) asks where an invariant is enforced and how to check it. The [testing guide](../../TESTING.md#matching-project-ci) uses fixed fixtures and explicit expectations for skill changes.

## Verification and rollout

- [x] The new discovery test failed on 1.3.0 with exit 2. The updated checker lists only the expected files in the selected project. The shell suite covers all three layouts, paths with spaces, symlink exclusions, missing dependencies, invalid roots and absence of Mix calls during discovery.
- [x] On a copied installation, `scripts/harness-check.sh guidance --mix-root elixir` found five Phoenix 1.8.19 topic guides and both the rules file and packaged skill for Sobelow 0.20.0.
- [x] The nested full gate passed on Elixir 1.20.5 and OTP 28.5. Formatting, compilation with warnings as errors, four tests, strict Credo, Sobelow, Dialyzer and a separate strict Sobelow scan passed. The fixture does not use UsageRules. No model comparison or third-party plugin run was performed.
- [x] Template checks, Bash syntax, shell tests, skill validation and whitespace checks passed.

Update the checker and skill together in existing installations. The default check mode is unchanged. No application migration or deployment is needed.
