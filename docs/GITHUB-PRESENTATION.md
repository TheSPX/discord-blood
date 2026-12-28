# GitHub repository presentation

This document records the GitHub-facing presentation prepared for the `v0.13.1-preview` hotfix. The README redesign, documentation organization and community templates are part of the hotfix; the repository description and topics were applied in GitHub repository settings during publication. The `v0.13.2-preview` toolchain compatibility release, the `v0.14.0-preview` release and the `v0.15.0-preview` release candidate reuse the same presentation with updated version, test-count and toolchain references.

## Repository description

> A Discord SDK and bot CLI written entirely in Blood — REST, Gateway, slash commands, components, modals, collectors, moderation and deterministic offline tests.

## Topics

`blood`, `blood-language`, `discord`, `discord-api`, `discord-bot`, `discord-sdk`, `discord-blood`, `sdk`, `gateway`, `rest-api`, `slash-commands`, `discord-components`, `modals`, `automoderation`, `bot-framework`

## Comparison with mature SDK repositories

The organization was reviewed against [Discord.js](https://github.com/discordjs/discord.js) and [Discord.py](https://github.com/Rapptz/discord.py) for structure and readability only; no branding, wording or assets were copied.

| Repository | What works well | Applied to Discord Blood |
| --- | --- | --- |
| Discord.js | Centered logo, compact badge row, short About section, clear package/link lists, concise Contributing and Help sections. | Centered logo and title, accurate badge row, short introduction, compact navigation and link tables, concise Contributing and Security sections. |
| Discord.py | One-line description, short Key Features list, clear Installing section, complete Quick Example and Bot Example, short Links list. | One-line tagline, concise "Why Discord Blood?" highlights, requirements and installation steps, a complete Blood bot example, examples table and documentation navigation. |
| Both | The top of the README is scannable; details live in linked documentation instead of long prose. | Removed development reports and historical verification logs from the main README; detailed records live in `docs/`, `docs/history/` and the changelog. |

## README presentation

- Centered logo, title, tagline, accurate badges and a compact navigation row.
- Concise introduction, preview-status note and "Why Discord Blood?" highlights.
- Feature overview, requirements, installation, practical Blood example, examples, CLI, documentation navigation, repository layout, security limitations, contributing and license.
- Removed detailed development reports and historical verification logs from the main README; those records remain in [CHANGELOG.md](../CHANGELOG.md), [TESTING.md](TESTING.md), [PERFORMANCE.md](PERFORMANCE.md), [docs/history/](history/README.md) and the release notes.
- Kept private identifiers, personal contact details and account-specific CI details out of the main README.

## Historical records

Lengthy historical reports are organized under [docs/history/](history/README.md):

- [v0.10 roadmap proposal](history/roadmap-0.10-proposal.md)
- [Testing records 0.4–0.12](history/testing-0.4-to-0.12.md)
- [API verification records 0.7–0.9](history/api-verification-0.7-to-0.9.md)
- [Live verification record 0.13.0](history/live-verification-0.13.0.md)

Historical release notes remain separate files in `docs/`.

## Rendered Markdown verification

- Rendered `README.md` through the GitHub Markdown API (`mode: gfm`, repository context `ayoubboto/discord-blood`) and reviewed the result in a browser at 1280×900 after the final presentation edits.
- Confirmed the logo, badges, navigation links, alert, "Why Discord Blood?" highlights, tables, code blocks and headings render cleanly.
- Checked all relative Markdown links and the logo path; no broken links or invalid UTF-8/mojibake.
- External badge URLs were checked for HTTP 200 responses.

## Publication checklist

- [x] Review and approve the README and hotfix commits.
- [x] Set the repository description and topics in GitHub repository settings.
- [x] Tag and publish `v0.13.1-preview` after approval; source and Windows archives and `SHA256SUMS` are published with the release.
- [x] Tag and publish `v0.13.2-preview` after approval; source and Windows archives and `SHA256SUMS` are published with the release.
- [x] Tag and publish `v0.14.0-preview` after approval; source and Windows archives and `SHA256SUMS` are published with the release.
- [ ] Publish `v0.15.0-preview` after approval; the local annotated tag, source and Windows archives and `SHA256SUMS` are prepared as an offline release candidate and have not been pushed or published.
