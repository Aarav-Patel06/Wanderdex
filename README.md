<div align="center">

<img src="public/sprites/preview2_8x.png" alt="A pixel-art map pin, a red passport, and a plane trailing a dotted line" width="560">

# Wanderdex

**Collect places. Build your world.**

A personal travel passport styled like a retro 8-bit game.<br>
Paste a Google or Apple Maps link, type a place, or pick a photo, and it lands as a pixel pin on your **Overworld** map.

[**Live app →**](https://wanderdex.vercel.app)

![Next.js](https://img.shields.io/badge/Next.js_16-000000?style=flat-square&logo=nextdotjs&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=flat-square&logo=typescript&logoColor=white)
![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-06B6D4?style=flat-square&logo=tailwindcss&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3FCF8E?style=flat-square&logo=supabase&logoColor=white)
![MapLibre](https://img.shields.io/badge/MapLibre_GL-396CB2?style=flat-square&logo=maplibre&logoColor=white)
![Gemini](https://img.shields.io/badge/Gemini-8E75B2?style=flat-square&logo=googlegemini&logoColor=white)
![Vercel](https://img.shields.io/badge/Vercel-000000?style=flat-square&logo=vercel&logoColor=white)

</div>

---

## Contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Docs](#docs)
- [Getting started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Local setup](#local-setup)
  - [Environment variables](#environment-variables)
  - [Database (Supabase)](#database-supabase)
  - [Google Cloud (Places API)](#google-cloud-places-api)
  - [Gemini](#gemini)
- [Running](#running)
- [Country shapes](#country-shapes)
- [Deployment](#deployment)
  - [Supabase keep-alive](#supabase-keep-alive)

## Features

<img src="public/sprites/preview_8x.png" alt="Pixel-art map pins for food, cafe, bar, museum, landmark, park, shopping, stay, entertainment, and other" width="100%">

| | |
|---|---|
| 🔗 **Paste a link** | Drop in a Google or Apple Maps link and the place is found for you. |
| ✏️ **Type a location** | Describe it in plain words ("the ramen place near Shinjuku station"); Gemini reads the text and Google Places finds the match. |
| 📷 **Upload a photo** | Its GPS data is read in your browser to find what's nearby. The photo itself is never uploaded. |
| 🧳 **Import a trip** | Pick a whole trip's photos at once; they're grouped into stops and matched to places. |
| 📍 **Drop a pin** | When nothing matches, place it on the map by hand. |
| 🗺️ **The Overworld** | A zoomable, pixelated world map with a pin sprite per category, and every country you've visited filled in. |
| ⭐ **Rate and note** | Score each visit 1–10, add notes, and filter your visits by category, city, country, or date. |
| 🏆 **Profile stats** | Places discovered, countries out of 195, continents out of 7, total visits, and your first visit. Export everything as CSV or JSON. |
| 🎮 **Game touches** | "New place discovered!" toasts, RPG-style dialogs, game-style copy, and a hidden passport secret. |

Works on phones (from 375px wide) and desktops, and runs entirely on free tiers.

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Next.js (App Router) + TypeScript |
| UI | Tailwind CSS, shadcn/ui, [8bitcn](https://www.8bitcn.com), Pixelarticons |
| Fonts | Press Start 2P (headings, buttons), VT323 (body) |
| Map | MapLibre GL JS with OpenFreeMap tiles |
| Database and auth | Supabase (Postgres, Auth, Row Level Security) |
| Place lookup | Google Places API (New) |
| Text parsing | Gemini |
| Hosting | Vercel |

## Docs

| Doc | What's in it |
|---|---|
| [`docs/SPEC.md`](docs/SPEC.md) | The full spec: the source of truth |
| [`docs/DECISIONS.md`](docs/DECISIONS.md) | Choices made along the way |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | The Trip Photos import pipeline and its cost layers, with benchmark numbers |
| [`docs/design/design-sheet.png`](docs/design/design-sheet.png) | The design reference |

## Getting started

### Prerequisites

- **Node.js 22** (`node -v` should print `v22.x`)
- **pnpm 12**. If you don't have it: `npm install -g pnpm@12`. The exact version is pinned in `package.json` (`packageManager`), and pnpm switches to it by itself.
- Accounts (all free tiers): **Supabase**, **Google Cloud** (Places API (New)), **Google AI Studio** (Gemini), **Vercel**, and this **GitHub** repo.

> [!NOTE]
> All commands below work in Windows PowerShell 5.1.

### Local setup

```powershell
git clone https://github.com/Aarav-Patel06/Wanderdex.git
cd Wanderdex
pnpm install
Copy-Item .env.example .env.local
```

Then fill in `.env.local` (it's git-ignored; never commit it).

### Environment variables

[`.env.example`](.env.example) lists every name.

> [!IMPORTANT]
> Only the two `NEXT_PUBLIC_` variables are public. Everything else is a server-side secret and must never get a `NEXT_PUBLIC_` prefix.

| Name | What it's for | Where to get it |
|---|---|---|
| `NEXT_PUBLIC_SUPABASE_URL` | The Supabase project (browser and server) | Supabase → Project Settings → API |
| `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Signed-in requests under Row Level Security | Supabase → Project Settings → API Keys (publishable key; older projects: `anon`) |
| `SUPABASE_SECRET_KEY` | Server only: writes shared places, signup, rate-limit logs, `/api/health` | Supabase → Project Settings → API Keys (secret key; older projects: `service_role`) |
| `GOOGLE_PLACES_API_KEY` | Server only: Places API (New) Text Search and Nearby Search | Google Cloud → APIs & Services → Credentials (see [below](#google-cloud-places-api)) |
| `GEMINI_API_KEY` | Server only: reads Type Location text | Google AI Studio → Get API key |
| `RESOLVE_SIGNING_SECRET` | Server only: signs every lookup result, so a save can't invent a shared place. Without it, lookups and saves fail. Changing it invalidates confirmation cards that are open (they're valid for 24 h). | Any long random string (see below) |
| `HEALTH_PING_TOKEN` | Bearer token for `GET /api/health`, the keep-alive target. Same value in Vercel and in the GitHub secret. Empty = every ping is refused. | Any long random string (see below) |
| `ANTHROPIC_API_KEY` | Not used. Reserved for the optional Claude Haiku fallback, which isn't built. Leave empty. | — |

To make a random secret in PowerShell (64 hex characters), run this once for each of `RESOLVE_SIGNING_SECRET` and `HEALTH_PING_TOKEN`:

```powershell
$b = New-Object byte[] 32; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); -join ($b | ForEach-Object { $_.ToString("x2") })
```

### Database (Supabase)

Migrations are applied **by hand** in the Supabase SQL Editor (the Supabase CLI isn't used). Run each file **once**, **in this order**:

| # | File | What it does |
|---|---|---|
| 1 | [`20260928000000_init.sql`](supabase/migrations/20260928000000_init.sql) | Types, the `profiles` / `places` / `visits` / `resolve_log` tables, indexes, the `updated_at` trigger, and Row Level Security |
| 2 | [`20260929000000_tighten_grants.sql`](supabase/migrations/20260929000000_tighten_grants.sql) | Revokes Supabase's default table privileges and grants back only what signed-in users need |
| 3 | [`20261004000000_google_call_log.sql`](supabase/migrations/20261004000000_google_call_log.sql) | The `google_call_log` table for the monthly Google cap (server only) |
| 4 | [`20261006000000_more_categories.sql`](supabase/migrations/20261006000000_more_categories.sql) | The Sports, Campus, Airport, and City categories |
| 5 | [`20261006010000_trip_import.sql`](supabase/migrations/20261006010000_trip_import.sql) | Trip Photos: the shared `nearby_cache` and `import_log` tables (server only), and `visits.import_id` / `import_stop` with their unique index |
| 6 | [`20261104120000_restore_set_updated_at_search_path.sql`](supabase/migrations/20261104120000_restore_set_updated_at_search_path.sql) | Puts back `set search_path = ''` on `set_updated_at()`, which another app on the same Supabase project had overwritten |

For each file: copy it to the clipboard, then in Supabase open **SQL Editor** → **New query**, paste, and click **Run**.

<details>
<summary><b>Clipboard commands for each migration</b></summary>

<br>

Run one line, paste and run it in Supabase, then the next line.

```powershell
Get-Content supabase\migrations\20260928000000_init.sql -Raw | Set-Clipboard
Get-Content supabase\migrations\20260929000000_tighten_grants.sql -Raw | Set-Clipboard
Get-Content supabase\migrations\20261004000000_google_call_log.sql -Raw | Set-Clipboard
Get-Content supabase\migrations\20261006000000_more_categories.sql -Raw | Set-Clipboard
Get-Content supabase\migrations\20261006010000_trip_import.sql -Raw | Set-Clipboard
Get-Content supabase\migrations\20261104120000_restore_set_updated_at_search_path.sql -Raw | Set-Clipboard
```

</details>

Auth settings (SPEC §10), under Supabase → Authentication:

- **Email confirmations: off** (Sign In / Providers → Email → "Confirm email"). Usernames sign in with a hidden `<username>@wanderdex.local` email, which can't receive mail.
- **Rate limits: on** (the defaults are fine).

### Google Cloud (Places API)

1. Create a project and enable **only** Places API (New).
2. Create an API key and restrict it to Places API (New) (APIs & Services → Credentials → the key → API restrictions).
3. Add a **budget alert** (e.g. $5) on the billing account.
4. Once the billing account is upgraded from the Free Trial (the quota settings are locked until then), set daily quota caps of 150/day on `SearchTextRequest` and `SearchNearbyRequest` (APIs & Services → Places API (New) → Quotas).

The app also limits itself: 60 lookups an hour and 300 a day per user, and 4,500 Google calls a month per SKU across all users (`src/lib/rate-limits.ts`, SPEC §17).

### Gemini

Create a key in Google AI Studio (free tier). If Gemini fails or hits its limit, Type Location falls back to searching the raw text, so the app keeps working without it.

## Running

```powershell
pnpm dev     # dev server at http://localhost:3000
pnpm test    # unit tests (Vitest)
pnpm lint    # ESLint
pnpm bench:import   # Trip Photos benchmark: a synthetic trip through the grouping and the lookups (not part of pnpm test)
pnpm build   # production build
pnpm start   # serve the production build locally (after pnpm build)
```

<details>
<summary><b>Testing on a phone</b></summary>

<br>

To try it on a phone on the same Wi-Fi, open the **Network** address that `pnpm dev` prints (e.g. `http://192.168.1.20:3000`). To check the production build on a phone, run `pnpm build`, then `pnpm start -H 0.0.0.0`, and open `http://<this PC's IP>:3000` (`ipconfig` shows the IPv4 address).

> [!WARNING]
> Don't run `pnpm dev` and `pnpm start` on the same port at once: on Windows, requests can land on either server.

</details>

## Country shapes

[`public/geo/countries.geojson`](public/geo/countries.geojson) (the visited-country fill, SPEC §13.3, and the country of a dropped pin when Google has nothing nearby) is made from Natural Earth's 1:50m admin-0 countries (public domain), release v5.1.2. It keeps only `ISO_A2_EH`, is grown 8 km out to sea along the coasts (not across land borders; the map's water hides the excess), and is simplified to about 5 km.

<details>
<summary><b>Regenerating the file</b></summary>

<br>

From the repo root (mapshaper runs once through `pnpm dlx`; it isn't a dependency):

```powershell
Invoke-WebRequest https://raw.githubusercontent.com/nvkelso/natural-earth-vector/v5.1.2/geojson/ne_50m_admin_0_countries.geojson -OutFile "$env:TEMP\ne_50m_admin_0_countries.geojson"
pnpm dlx mapshaper@0.7.72 -i "$env:TEMP\ne_50m_admin_0_countries.geojson" -filter-fields ISO_A2_EH -buffer 8km topological quad-segs=2 -simplify interval=5000 keep-shapes -o public/geo/countries.geojson precision=0.01
```

These two commands reproduce the committed file byte for byte; `git status` should show no change afterwards.

</details>

## Deployment

Production runs on Vercel (Hobby), connected to this repo: pushes to `main` deploy to production, and pull requests get preview deployments. No `vercel.json` is needed: Vercel picks pnpm from the lockfile, pnpm switches itself to the pinned version, and `engines` in `package.json` selects Node 22.

Under the Vercel project's **Settings → Environment Variables**, add every variable from `.env.local` except `ANTHROPIC_API_KEY`, with the same values (`RESOLVE_SIGNING_SECRET` and `HEALTH_PING_TOKEN` can be new random strings, but `HEALTH_PING_TOKEN` must then match the GitHub secret below). Redeploy after changing a variable.

### Supabase keep-alive

Free Supabase projects pause after 7 days without activity. [`.github/workflows/keepalive.yml`](.github/workflows/keepalive.yml) calls the production `GET /api/health` every 3 days (`0 12 */3 * *`, 12:00 UTC), which runs a trivial database query. It needs, under the GitHub repo's Settings → Secrets and variables → Actions:

- **Secret** `HEALTH_PING_TOKEN`: the same value as in Vercel.
- **Variable** `SITE_URL`: the production URL, e.g. `https://wanderdex.vercel.app`.

The run fails on anything but HTTP 200. To run it by hand: Actions tab → **Supabase keep-alive** → **Run workflow**. To check the endpoint from PowerShell:

```powershell
Invoke-RestMethod https://wanderdex.vercel.app/api/health -Headers @{ Authorization = "Bearer <HEALTH_PING_TOKEN>" }
```

It answers `ok : True`. A wrong or missing token gives a 401.

> [!CAUTION]
> **The 60-day rule:** GitHub disables scheduled workflows in public repos after 60 days without repository activity (commits count; the workflow's own runs don't). GitHub emails a warning first. Once it's disabled, Supabase will pause about a week later.
>
> To turn it back on: open the repo's **Actions** tab, pick **Supabase keep-alive** in the left list, click **Enable workflow** on the banner, then **Run workflow** once to check that it passes. If the Supabase project has already paused, restore it from the Supabase dashboard first.
