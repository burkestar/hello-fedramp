# Security Policy

## Reporting a Vulnerability

Report suspected vulnerabilities privately via GitHub's "Report a
vulnerability" flow under this repository's Security tab, or by emailing
the maintainer listed in the repository owner profile. Do not open a
public issue for a suspected vulnerability.

Include: affected component/file, reproduction steps, and impact. Expect
an acknowledgment within 5 business days.

## Supported Versions

Only the most recent commit on `main` is supported. There are no
long-lived release branches.

## Scanning in place

Every push and pull request runs `gosec` (static analysis), `govulncheck`
(known-vulnerability scanning against the Go standard library and any
dependencies), and `trivy` (container image scanning, build fails on
HIGH/CRITICAL findings) — see `.github/workflows/ci.yml`.
