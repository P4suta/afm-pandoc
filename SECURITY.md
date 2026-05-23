# Security policy

## Reporting a vulnerability

If you discover a security vulnerability in afm-pandoc — a command
injection through filenames or front-matter values, an HTML-escape
bypass, or anything with exploitative potential — **do not open a public
issue**. Instead:

1. Preferred: open a private report via
   [GitHub Security Advisories](https://github.com/P4suta/afm-pandoc/security/advisories/new).
2. Alternative: email the maintainer at
   `42543015+P4suta@users.noreply.github.com` with the subject
   `[afm-pandoc security] <short summary>`.

## Response expectations

- We acknowledge reports within **7 days**.
- Triage, patch, and coordinated disclosure typically complete within
  **30–60 days** for high-severity issues, faster for critical ones.

## Scope

In scope:
- Command injection from any document content reaching the `afm` CLI
  invocation.
- Path traversal in filter helpers.
- HTML-escape bypass when emitting RawBlock back into Pandoc.

Out of scope:
- Vulnerabilities in afm itself — please report those at
  <https://github.com/P4suta/afm/security/advisories/new>.
- Vulnerabilities in Pandoc — report upstream at
  <https://github.com/jgm/pandoc/security>.

## Supported versions

afm-pandoc is pre-1.0. Only the `main` branch is supported.

| Version | Supported |
|---|---|
| main  | ✅ |
| <1.0  | ❌ (use main) |
