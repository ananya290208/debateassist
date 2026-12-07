# MSDL Debate Judge Assistant

A responsive **Flutter** companion application for **Massachusetts Speech & Debate League (MSDL)** judges running **Lincoln-Douglas (LD — 1v1)** and **Public Forum (PF — 2v2)** rounds alongside **Tabroom.com**.

> **Note:** [Tabroom.com](https://www.tabroom.com) remains the official MSDL ballot entry system.

## Features
- **Format-Aware Timers:** Full default speech schedules and independent Blue/Red side prep timers for both **LD** (7 speeches + 4:00 prep/side) and **PF** (11 speeches + 2:00 prep/side), with Start/Pause, Reset, Next Speech, `-15s`/`+15s` prep nudges, and optional end-of-time audio beep.
- **Round Setup & Flow Notes:** Division selector (Varsity / Novice / JV/Open), Round #, Room #, editable Resolution/Topic with MSDL sample presets, interactive speech completion checklist (`X/N Done`), and per-speech flow note editors.
- **5-Parameter Rubric & Speaker Points:** 1.0–10.0 (0.5 step) grading across *Case & Argumentation*, *Evidence & Analysis*, *Refutation & Clash*, *Cross-Examination / Questioning*, and *Delivery & Etiquette*, with live averages/totals and editable/auto-synced Speaker Points (`25.0–30.0`, supporting decimal scores like `27.5` or `28.2`).
- **Decision, RFD & Ballot Summary:** Winner selector with automatic **Low-Point Win** warning badge, RFD & per-side feedback editors, MSDL **Quick Guide**, sample LD/PF rounds, and Tabroom-ready **Copy / Download `.txt` / `.md`** export.
- **Auto-Save:** Automatically persists all round state locally (`SharedPreferences` / `localStorage` on web).

## Running Locally

```bash
flutter pub get
flutter run -d chrome      # Web
flutter run -d windows     # Windows Desktop
```

## Deployment (`https://debateassist.aananya.in`)

Pushing to `main` automatically runs [.github/workflows/deploy-pages.yml](.github/workflows/deploy-pages.yml), which analyzes, tests, builds Flutter Web (`--base-href "/"`), adds `CNAME` (`debateassist.aananya.in`), and deploys to GitHub Pages.

### One-Time Setup
1. **GoDaddy DNS** (for `aananya.in`): Add a `CNAME` record:
   - **Type:** `CNAME`
   - **Name / Host:** `debateassist`
   - **Value / Points to:** `ananya290208.github.io`
2. **GitHub Repository Settings → Pages**:
   - **Source:** `GitHub Actions`
   - **Custom domain:** `debateassist.aananya.in` (then check **Enforce HTTPS** once DNS verifies)
