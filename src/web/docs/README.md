> Status: Current | Last updated: 2026-12-18

# Web documentation

| Document                                                   | Status     | Last updated |
| ---------------------------------------------------------- | ---------- | ------------ |
| [Agent instructions](../AGENTS.md)                         | Current    | 2026-12-13   |
| [Claude pointer](../CLAUDE.md)                             | Current    | 2026-12-13   |
| [Gemini pointer](../GEMINI.md)                             | Current    | 2026-12-13   |
| [Copilot instructions](../.github/copilot-instructions.md) | Current    | 2026-12-13   |
| [Git authorship governance](GIT_GOVERNANCE.md)             | Current    | 2026-12-13   |
| [Architecture](ARCHITECTURE.md)                            | Current    | 2026-12-18   |
| [Design implementation](DESIGN_IMPLEMENTATION.md)          | Current    | 2026-12-14   |
| [Decisions](DECISIONS.md)                                  | Current    | 2026-12-14   |
| [Deployment](DEPLOYMENT.md)                                | Current    | 2026-12-05   |
| [Changelog](../CHANGELOG.md)                               | Current    | 2026-12-18   |
| [Local verification](LOCAL_DEVELOPMENT.md)                 | Current    | 2026-12-13   |
| [Archive](archive)                                         | Historical | 2026-12-05   |

[Backend documentation hub](https://github.com/aabdulrafay/healthdastaanbackend/blob/development/docs/README.md)

## Archive reconciliation

| Archive source                             | Current coverage                                                                                                                                                                                                                             |
| ------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `WEB_DETAILS_AND_CURRENT_STATE.md`         | [Architecture](ARCHITECTURE.md) and [deployment](DEPLOYMENT.md) cover live routes, session boundaries, request handling and verification.                                                                                                    |
| `HEALTHDASTAAN_PROJECT_EXPLANATION_WEB.md` | [Architecture](ARCHITECTURE.md), [design implementation](DESIGN_IMPLEMENTATION.md) and [deployment](DEPLOYMENT.md) cover repository layout, i18n, portals, shared components and local tooling.                                              |
| `theme.md`                                 | [Design implementation](DESIGN_IMPLEMENTATION.md) describes the palette, CSS tokens, typography, components and theme behavior.                                                                                                              |
| `temp.md`                                  | The [backend documentation hub](https://github.com/aabdulrafay/healthdastaanbackend/blob/development/docs/README.md) indexes the current backend architecture, API guides, schema and validation that supersede the historical scratch copy. |

The [pull request checklist](../.github/pull_request_template.md) records documentation and test evidence. The [documentation workflow](../.github/workflows/docs-links.yml) checks Markdown links.
