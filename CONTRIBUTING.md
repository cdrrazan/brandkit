# Contributing to BrandKit

Thanks for wanting to help out. BrandKit is a small Ruby CLI, so the setup is quick.

## Development setup

You need Ruby 3.2 or newer (the repo pins its version in `.ruby-version`) and Bundler.

```bash
git clone https://github.com/cdrrazan/brandkit.git
cd brandkit
bundle install
cp .env.example .env   # then fill in your Namecheap API credentials
ruby bin/brandkit
```

Domain checks need Namecheap API access. See [Configuration](README.md#configuration) for every variable.

## Branches

- Base branch: `main`.
- Name branches `type/short-description`, for example `feat/bluesky-support` or `fix/domain-table-status`.
  If there's an issue for it, include the number: `fix/12-domain-table-status`.

## Commit messages

We use [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add Bluesky to social platforms
fix: show taken domains correctly in the suggestions table
docs: explain the CLIENT_IP variable
```

Types: `feat`, `fix`, `refactor`, `test`, `docs`, `style`, `chore`, `build`, `ci`, `perf`.
Keep each commit to one concern.

## Code style

The project uses [Standard Ruby](https://github.com/standardrb/standard).

```bash
bundle exec standardrb        # lint
bundle exec standardrb --fix  # safe autocorrect
```

Existing offenses are tracked in `.standard_todo.yml`. New code should not add to it; if you touch a listed
file, fixing its offenses in a separate `style:` commit is welcome.

### Naming

- `snake_case` for methods, variables and file names
- `CamelCase` for classes and modules
- `SCREAMING_SNAKE_CASE` for constants
- Predicate methods end in `?`, dangerous methods end in `!`
- File paths match the constant they define (`lib/brandkit/clients/domain_checker.rb` → `Clients::DomainChecker`)

### Comments

- YARD docs on every class, module and public method (`@param`, `@return`, `@raise`, `@example` where useful).
- Inline comments explain *why*, not *what*.

## Tests

There's no test suite yet. Adding RSpec coverage is the most useful contribution right now. If you add tests,
use RSpec and run them with `bundle exec rspec`.

Until then, CI checks syntax, runs the linter and builds the gem. Please run the same locally:

```bash
for f in bin/brandkit $(git ls-files 'lib/**/*.rb'); do ruby -wc "$f"; done
bundle exec standardrb
gem build brandkit.gemspec
```

## Pull requests

1. Fork the repo and create your branch from `main`.
2. Make your change, with docs updated if behaviour, config or commands change.
3. Add an entry under `Unreleased` in `CHANGELOG.md` for anything user-facing.
4. Open a PR and fill in the template. CI must be green.

## Code of Conduct

This project follows the [Contributor Covenant](CODE_OF_CONDUCT.md). By taking part you agree to uphold it.
