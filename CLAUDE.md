# CLAUDE.md

Project instructions for Claude Code. This repo is built to a production-grade standard from the first commit. Follow everything here unless Rajan says otherwise in the session.

## Project

- **Name:** BrandKit (`brandkit` gem)
- **What it is:** Interactive Ruby CLI that checks domain availability (Namecheap API) and social media username availability, for people naming a product or brand
- **Repo:** `cdrrazan/brandkit` · **Visibility:** public
- **Stack:** Ruby ≥ 3.2 (`.ruby-version` 3.4) · tty-prompt / tty-table · HTTParty · dotenv · Standard Ruby
- **Live / demo:** https://rubygems.org/gems/brandkit
- **Author:** Rajan Bhattarai (@cdrrazan) · github@rajan.dev

## Where planning lives

- **Tickets:** GitHub issues

Read freely, and follow links (task → card → Notion page) before acting. Creating, moving, completing or commenting needs Rajan's OK for that item.

## Commands

Verified commands. Never document a command that doesn't work.

```bash
bundle install                      # install deps
cp .env.example .env                # then fill in Namecheap credentials
ruby bin/brandkit                   # run interactively
ruby bin/brandkit --domain=example  # skip the domain prompt
bundle exec standardrb              # lint (existing offenses tracked in .standard_todo.yml)
bundle exec standardrb --fix        # safe autocorrect
gem build brandkit.gemspec          # build the gem
docker compose run --rm cli ruby bin/brandkit   # run in Docker
```

No test suite yet: add RSpec (`spec/`, `bundle exec rspec`) with the first spec, and add it to CI.

## How to work in this repo

1. **TDD for all Ruby work, with RSpec.** Write the failing spec first, then the implementation, then refactor. No feature or bug fix lands without a spec.
2. **Before finishing any task:** tests pass, the linter is clean, and docs are updated (README, `docs/`, CHANGELOG `Unreleased`, `.env.example`) if behaviour, config or commands changed.
3. **Commit only when Rajan asks** ("commit", "commit this"; an approved `/rsynk-dev-ship` plan counts), then in small, atomic commits. If Rajan says "don't commit", "I'll commit" or "review only", leave changes unstaged and hand back suggested commit messages instead. One concern per commit, using Conventional Commits:
   `feat:` `fix:` `refactor:` `test:` `docs:` `style:` `chore:` `build:` `ci:` `perf:`
   Example: `feat(billing): add annual plan toggle`
4. **Branches:**
   - **Base branch:** `develop` if it exists on origin, else `main`. Flow: feature → `develop` → `main`.
     `BASE=$(git ls-remote --exit-code --heads origin develop >/dev/null 2>&1 && echo develop || echo main)`
   - **Never commit directly to `develop` or `main`.** Always: create branch → commit → push → open a PR into `$BASE`. Only exception: Rajan explicitly says "commit to main" (or "straight to main"); then commit and push to `main` that one time.
   - **Branch name:** `type/TICKET-desc` (e.g. `feat/PROJ-123-login-otp`), or `type/desc` when there's no ticket. `type` is the Conventional Commit type.
   - **Push and PRs need Rajan's OK.** Never force-push, never merge a PR.
5. **Ask before:** adding a dependency, changing the DB schema in a destructive way, changing public APIs/routes/CLI flags/env var names, or any architectural change.
6. **Lead with one recommendation** and its reason; Rajan confirms decisions that shape scope or structure.
7. **Don't guess.** If context is missing, ask. Never invent URLs, credentials, version history or features in docs.

## Code standards

### Naming

- **Ruby:** `snake_case` methods/variables/files · `CamelCase` classes/modules · `SCREAMING_SNAKE_CASE` constants · predicates end in `?` · dangerous methods end in `!` · file paths match constants (Zeitwerk).
- **Names should say what something is or does.** No abbreviations except well-known ones (`id`, `url`, `html`).

### Comments and docs in code

- **YARD** on every class, module and public method: a summary line, plus `@param`, `@return`, `@raise`, and `@example` for non-obvious public APIs.
- **Inline comments explain *why*, not *what*:** business rules, workarounds, edge cases, non-obvious decisions. No noise comments. No commented-out code; git history keeps it.
- When you change code, update its comments in the same commit.

### Ruby gem / CLI

- Standard `bundle gem` layout · flags are parsed by hand from `ARGV` today; move to OptionParser before adding more · stdlib first, minimal dependencies · gemspec metadata complete (`homepage`, `source_code_uri`, `changelog_uri`, `bug_tracker_uri`, `rubygems_mfa_required`) · SemVer.
- Domain checks need live Namecheap credentials; social checks hit real sites. Stub HTTP in specs (WebMock) rather than calling them.

## Required repo files

Keep all of these present and accurate. Public-only items are marked (P).

| File | Purpose |
|---|---|
| `README.md` | Badges (real ones only), overview, features, tech stack, architecture (Mermaid), getting started, usage, project structure, contributing, license, funding (P, if fundable), author |
| `LICENSE` | MIT (P). Private repos: none unless Rajan decides otherwise. |
| `CONTRIBUTING.md` | Setup, branching, commit style, code style, tests |
| `CODE_OF_CONDUCT.md` (P) | Contributor Covenant v2.1, contact github@rajan.dev |
| `SECURITY.md` (P) | Supported versions, private reporting |
| `CHANGELOG.md` | Keep a Changelog + SemVer. Add entries under `Unreleased` as you go. |
| `.github/PULL_REQUEST_TEMPLATE.md` | Summary, type, checklist |
| `.github/ISSUE_TEMPLATE/` (P) | Bug/feature issue forms |
| `.github/CODEOWNERS` | `* @cdrrazan` |
| `.github/FUNDING.yml` (P) | Fundable project; add once sponsor handles are decided |
| `.github/workflows/ci.yml` | Syntax check + lint + gem build (+ tests once they exist) on push/PR |
| `.github/dependabot.yml` | Weekly, grouped minor/patch, open-PR limit 5, for each ecosystem |
| `.editorconfig`, `.gitignore`, `.gitattributes` | Consistent formatting and line endings |
| `.ruby-version` | Pinned runtime |
| `.env.example` | Every ENV key with no values, each commented |
| `docs/` | Not needed yet (small CLI); README covers architecture and configuration |

## Definition of done

- [ ] Specs written first (RSpec) and passing
- [ ] Linter clean
- [ ] Public methods/classes documented (YARD)
- [ ] README / `docs/` / `.env.example` updated if behaviour, config or commands changed
- [ ] `CHANGELOG.md` `Unreleased` entry added for user-facing changes
- [ ] Atomic Conventional Commits, no secrets committed
- [ ] CI green

## Never

- Commit secrets or `.env` (Namecheap API keys)
- Force-push, or commit directly to `develop` / `main` (unless Rajan explicitly says "commit to main")
- Mix unrelated changes in one commit
- Add dependencies without asking
- Write placeholder images, fake badges, or invented docs content
- Rename public APIs, routes, DB columns, env vars or CLI flags without explicit approval
- Start, stop or restart the app, servers, Docker or background processes unless asked
