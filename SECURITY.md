# Security Policy

## Supported versions

BrandKit hasn't cut a tagged release yet. Security fixes land on `main` and in the next release.

| Version | Supported |
|---|---|
| `main` (latest) | ✅ |
| older commits | ❌ |

## Reporting a vulnerability

Please **don't open a public issue** for security problems.

Report privately through either:

- [GitHub private vulnerability reporting](https://github.com/cdrrazan/brandkit/security/advisories/new), or
- email to **github@rajan.dev**

Include what you found, steps to reproduce, and the impact you expect. You'll get an acknowledgement within a
few days, and a fix or a plan once the report is confirmed.

## Handling secrets

BrandKit reads Namecheap API credentials from environment variables or a local `.env` file. `.env` is
gitignored; never commit it, and never paste real credentials into issues or pull requests.
