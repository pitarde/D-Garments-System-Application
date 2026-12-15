# Feature folders

One folder per module (see `04-Module-Specifications.md`). Folders are added when their sprint starts.

| Folder | Module | Sprint |
|---|---|---|
| `auth/` | M1 Accounts, login, profiles | 0 (placeholder), 1 |
| `catalog/` | M2 Garments, operations, price list | 2 |
| `output/` | M3 Inside output entry and review | 3 |
| `outside/` | M4 Outside work and delivery | 4 |
| `payroll/` | M5 Payroll, early payout, payments | 5 |
| `analytics/` | M6 Analytics and reports | 6 |
| `admin/` | M7 Administration and audit | 7 |

Shared code lives in `lib/core/` (config, theme, i18n, Supabase, later the offline database and sync).
