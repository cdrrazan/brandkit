# BrandKit: domain and social username availability checker CLI

[![CI](https://github.com/cdrrazan/brandkit/actions/workflows/ci.yml/badge.svg)](https://github.com/cdrrazan/brandkit/actions/workflows/ci.yml)
[![Gem Version](https://img.shields.io/gem/v/brandkit.svg)](https://rubygems.org/gems/brandkit)
[![Ruby](https://img.shields.io/badge/ruby-%3E%3D%203.2-CC342D.svg?logo=ruby)](https://www.ruby-lang.org/)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**BrandKit** is an interactive Ruby CLI that checks whether a domain name and the matching social media
usernames are free, in one run. It asks Namecheap's API about the domain (or a whole set of popular TLDs),
then checks the same name on GitHub, Twitter, Instagram, TikTok, LinkedIn and more. Handy when you're naming a
product, a side project or your personal brand and want to know what you can actually claim.

## Table of contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [How it works](#how-it-works)
- [Getting started](#getting-started)
- [Configuration](#configuration)
- [Usage](#usage)
- [Project structure](#project-structure)
- [Development](#development)
- [Contributing](#contributing)
- [License](#license)
- [Author](#author)

## Features

| | Feature | Details |
|---|---|---|
| 🌐 | **Domain check** | Give a full domain (`example.com`) and BrandKit checks it through the Namecheap API, with a registration link when it's free. |
| 🧭 | **TLD suggestions** | Give a bare name (`example`) and it checks 14 popular extensions in one request (`.com`, `.net`, `.org`, `.io`, `.dev`, `.app`, `.co`, `.xyz`, `.tech`, `.site`, `.link`, `.me`, `.info`, `.blog`) and prints a table. |
| 📱 | **Social usernames** | Checks the same name on GitHub, Twitter, Instagram, Facebook, YouTube, TikTok, Pinterest, LinkedIn, Reddit and Threads. Pick any subset or all of them. |
| 💬 | **Interactive prompts** | Menus, multi-select and yes/no prompts via TTY::Prompt, with colored output and tables. |
| 🐳 | **Docker setup** | A `Dockerfile` and `docker-compose.yml` for running it without a local Ruby. |

> Social checks are a heuristic: BrandKit requests the public profile URL and treats anything other than a
> 200 response as "available". Platforms that block anonymous requests can report a taken name as free, so
> confirm on the platform before you rely on it.

## Tech stack

| Layer | Tool |
|---|---|
| Language | Ruby ≥ 3.2 (`.ruby-version`: 3.4) |
| Prompts and output | [tty-prompt](https://github.com/piotrmurach/tty-prompt) 0.23, [tty-table](https://github.com/piotrmurach/tty-table) 0.12, [colorize](https://github.com/fazibear/colorize) 1.1, [artii](https://github.com/miketierney/artii) 2.1 |
| HTTP | [HTTParty](https://github.com/jnunemaker/httparty) 0.23 (Namecheap), `Net::HTTP` (social profiles) |
| Config | [dotenv](https://github.com/bkeepers/dotenv) 3.1 |
| Domain data | [Namecheap API](https://www.namecheap.com/support/api/) (`namecheap.domains.check`) |
| Lint | [Standard Ruby](https://github.com/standardrb/standard) |

## How it works

```mermaid
flowchart LR
    user([You]) --> cli["bin/brandkit"]
    cli --> app["Clients::BrandKit<br/>prompts and output"]
    app --> dc["Clients::DomainChecker"]
    dc --> nc["Clients::NamecheapClient"]
    nc -->|namecheap.domains.check| nca[(Namecheap XML API)]
    app --> suc["Clients::SocialUsernameChecker"]
    suc -->|GET profile URL| social[(GitHub, Twitter,<br/>Instagram, ...)]
```

1. `bin/brandkit` starts `Clients::BrandKit`, which loads `.env` and shows the banner.
2. The domain comes from `--domain=` or a prompt. `DomainChecker` sends it (or the name plus every common
   TLD) to Namecheap in a single request.
3. If you opt in, `SocialUsernameChecker` checks the name without its extension (`example.com` → `example`)
   on the platforms you pick.

## Getting started

### Prerequisites

- Ruby 3.2 or newer and Bundler, **or** Docker with Docker Compose
- [Namecheap API access](https://www.namecheap.com/support/api/intro/): API user, API key, username, and your
  public IP whitelisted in the Namecheap dashboard
- An internet connection

### Install from source

```bash
git clone https://github.com/cdrrazan/brandkit.git
cd brandkit
bundle install
cp .env.example .env   # then fill in your Namecheap credentials
```

### With Docker

```bash
cp .env.example .env   # then fill in your Namecheap credentials
docker compose build
```

## Configuration

BrandKit reads these from the environment. A `.env` file in the project root is loaded automatically
(dotenv), and `docker-compose.yml` passes the same keys into the container. All four are required; a missing
one stops the run with a `KeyError`.

| Variable | What it is |
|---|---|
| `NAMECHEAP_API_USER` | Namecheap API user (usually your account username) |
| `NAMECHEAP_API_KEY` | Namecheap API key |
| `NAMECHEAP_USERNAME` | Namecheap account username |
| `CLIENT_IP` | Public IPv4 of the machine making the requests; it must be whitelisted for API access |

See [`.env.example`](.env.example) for a template.

## Usage

### Interactive

```bash
ruby bin/brandkit
```

You'll be asked for a domain, then whether to check social usernames and on which platforms.

### Skip the domain prompt

```bash
ruby bin/brandkit --domain=example.com   # exact domain
ruby bin/brandkit --domain=example       # bare name: checks all common TLDs
```

### In Docker

```bash
docker compose run --rm cli ruby bin/brandkit
docker compose run --rm cli ruby bin/brandkit --domain=example.com
```

### Example session

<details>
<summary>Checking <code>examplex</code> across TLDs and every social platform</summary>

```
  ____                      _ _  ___ _
|  _ \                    | | |/ (_) |
| |_) |_ __ __ _ _ __   __| | ' / _| |_
|  _ <| '__/ _` | '_ \ / _` |  < | | __|
| |_) | | | (_| | | | | (_| | . \| | |_
|____/|_|  \__,_|_| |_|\__,_|_|\_\_|\__|


🚀 Welcome to BrandKit

     The fastest way to check domain and
     social media username availability!

────────────────────────────────────────────────────────────
🌐 Enter domain (e.g. example or example.com): examplex

Top Domain Extensions:
┌─────────────────┬───────────────┐
│  Domain         │  Status       │
├─────────────────┼───────────────┤
│  examplex.com   │  ✔ Available  │
│  examplex.net   │  ✔ Available  │
│  examplex.org   │  ✔ Available  │
│  examplex.io    │  ✔ Available  │
│  examplex.dev   │  ✔ Available  │
│  examplex.app   │  ✔ Available  │
│  examplex.co    │  ✔ Available  │
│  examplex.xyz   │  ✔ Available  │
│  examplex.tech  │  ✔ Available  │
│  examplex.site  │  ✔ Available  │
└─────────────────┴───────────────┘

✦ Domain Status

🎉 Great news! Many domain extensions are available for ‘examplex’.

────────────────────────────────────────────────────────────
📱 Check if the username is available on social platforms? Yes

✔ Select platforms to check (space to select): 🌍 All supported platforms

┌─────────────────┬─────────────────┐
│   📡 Platform   │    🔍 Status    │
├─────────────────┼─────────────────┤
│     Github      │   ✔ Available   │
│     Twitter     │   ✔ Available   │
│    Instagram    │   ✔ Available   │
│    Facebook     │   ✔ Available   │
│     Youtube     │   ✔ Available   │
│     Tiktok      │   ✔ Available   │
│    Pinterest    │   ✔ Available   │
│    Linkedin     │   ✔ Available   │
│     Reddit      │   ✔ Available   │
│     Threads     │   ✔ Available   │
└─────────────────┴─────────────────┘
👋

          Thanks for using BrandKit!
      Start building your brand today. ✨

────────────────────────────────────────────────────────────

```

</details>

## Project structure

```text
brandkit/
├── bin/brandkit                      # CLI entry point
├── lib/brandkit/clients/
│   ├── brand_kit.rb                  # Clients::BrandKit: prompts, banners, overall flow
│   ├── domain_checker.rb             # Clients::DomainChecker: exact check and TLD suggestions
│   ├── namecheap_client.rb           # Clients::NamecheapClient: Namecheap XML API wrapper
│   └── social_username_checker.rb    # Clients::SocialUsernameChecker: profile URL checks
├── brandkit.gemspec
├── Dockerfile
├── docker-compose.yml
└── .env.example                      # required environment variables
```

## Development

```bash
bundle install
bundle exec standardrb          # lint
bundle exec standardrb --fix    # safe autocorrect
gem build brandkit.gemspec      # build the gem
```

There's no test suite yet. CI runs a syntax check, the linter and a gem build on every push and pull request.

## Contributing

Issues and pull requests are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md), and please follow the
[Code of Conduct](CODE_OF_CONDUCT.md). Security issues go through [SECURITY.md](SECURITY.md), not public issues.

## License

[MIT](LICENSE) © Rajan Bhattarai

## Acknowledgments

- [Namecheap API](https://www.namecheap.com/support/api/)
- [TTY Toolkit](https://ttytoolkit.org/)
- [Artii](https://github.com/miketierney/artii)
- [Colorize](https://github.com/fazibear/colorize)

## Author

**Rajan Bhattarai** · [@cdrrazan](https://github.com/cdrrazan) · [cdrrazan.com](https://cdrrazan.com)
