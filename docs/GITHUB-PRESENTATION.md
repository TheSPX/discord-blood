# GitHub repository presentation

This document records the GitHub-facing presentation prepared for the `v0.13.1-preview` hotfix. The README redesign is part of the hotfix; setting the repository description and topics in GitHub requires repository admin access and is intentionally left for publication.

## Proposed repository description

> A Discord SDK and bot CLI written entirely in Blood — REST, Gateway, slash commands, components, modals, collectors, moderation and deterministic offline tests.

## Proposed topics

`blood`, `blood-language`, `discord`, `discord-api`, `discord-bot`, `discord-sdk`, `discord-blood`, `sdk`, `gateway`, `rest-api`, `slash-commands`, `discord-components`, `modals`, `automoderation`, `bot-framework`

## README presentation

- Centered logo, title, tagline, accurate badges and a compact navigation row.
- Concise introduction and preview-status note.
- Feature overview, requirements, installation, practical Blood example, examples, CLI, documentation navigation, repository layout, security limitations, contributing and license.
- Removed detailed development reports and historical verification logs from the main README; those records remain in [CHANGELOG.md](../CHANGELOG.md), [TESTING.md](TESTING.md), [PERFORMANCE.md](PERFORMANCE.md) and the release notes.
- Kept private identifiers, personal contact details and account-specific CI/billing details out of the main README.

## Rendered Markdown verification

- Rendered `README.md` through the GitHub Markdown API (`mode: gfm`, repository context `ayoubboto/discord-blood`) and reviewed the result in a browser at 1280×900.
- Confirmed the logo, badges, navigation links, alert, tables, code blocks and headings render cleanly.
- Checked all relative Markdown links and the logo path; no broken links or invalid UTF-8/mojibake.
- External badge URLs were checked for HTTP 200 responses.

## Publication checklist

- [ ] Review and approve the README and hotfix commits.
- [ ] Set the repository description and topics in GitHub repository settings.
- [ ] Tag, package and publish `v0.13.1-preview` only after separate approval.
