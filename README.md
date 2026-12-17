# 🎟️ Ticket Tracker (`ticketwatch`)

**Automated movie ticket availability & seat-release alert bot (`ticketwatch`) with Telegram remote control.**
Monitor any movie, theatre, city, language, format, or date — and get instant alerts on Telegram, ntfy, or Discord the moment bookings open or held-back seats are released.

![Python](https://img.shields.io/badge/python-3.10%2B-blue)
![License](https://img.shields.io/badge/license-MIT-green)

---

## What It Does

Instead of manually refreshing ticket apps for big releases, `ticketwatch` polls on a configurable interval and notifies you when:

- **New bookings open** at any matching theatre, language, or format (`IMAX`, `3D`, `Infinity`, etc.)
- **Held-back seats are released** — theatres often unlock premium/blocked rows later; `ticketwatch` tracks per-price-tier counts and alerts on increases (e.g., `PLATINUM 0 -> 12`)
- **Re-opened shows appear** — each show is announced once, and announced again only if it sells out and returns
- **Scraping fails repeatedly** — sends a failure warning after consecutive errors (`alert_after_failures`) so silent breakages don't go unnoticed

---

## Quick Start

### 1. Clone and install

```bash
git clone https://github.com/HariharanJayavel/District-Ticker-Tracker.git
cd District-Ticker-Tracker
python -m venv .venv
```

Activate the virtual environment and install:

- **Windows (PowerShell):**
  ```powershell
  .\.venv\Scripts\Activate.ps1
  pip install -e .
  ```
- **Linux / macOS:**
  ```bash
  source .venv/bin/activate
  pip install -e .
  ```

### 2. Configure watches and secrets

Copy the example files and edit them:

- `config.example.yaml` → `config.yaml` (movie, city, theatres, dates, languages, formats, interval, notifiers)
- `.env.example` → `.env` (secrets only — never commit `.env`)

### 3. Verify and run

```bash
ticketwatch find --movie "Dune Part Three" --city chennai   # discover exact theatre names
ticketwatch test-notify                                    # verify Telegram / ntfy / Discord
ticketwatch once --dry-run                                 # preview alerts without sending
ticketwatch run                                            # run continuously on an interval
```

### Windows One-Click Scripts

For Windows users, two helper batch files are included in the repository root:

- **`start.bat`** — launches `ticketwatch run` inside a dedicated console window titled `District Ticket Tracker`
- **`stop.bat`** — cleanly stops the running tracker window and any associated `ticketwatch` / `python` process for this directory

---

## Telegram Setup & Bot Commands

### Setup

1. Message **@BotFather** on Telegram, run `/newbot`, and copy your bot token.
2. Send any message to your new bot, then visit `https://api.telegram.org/bot<TOKEN>/getUpdates` to find your `chat.id`.
3. Add both to `.env`:
   ```env
   TELEGRAM_BOT_TOKEN=123456:ABC-your-token-from-BotFather
   TELEGRAM_CHAT_ID=your-numeric-chat-id
   ```
   Only messages from `TELEGRAM_CHAT_ID` are accepted; messages from anyone else are ignored.

### Live Control Commands

Once `ticketwatch run` is active, you can manage watches and filters directly from Telegram without editing files or restarting:

| Command | Description |
|---|---|
| `/list` | Show running/paused status, interval, and all active watches |
| `/shows [n]` | List shows currently on sale for watch `n` (with filters applied) |
| `/theatres [n]` | List theatres currently showing watch `n` (default `1`) |
| `/theatre add <n> <name>` | Add a theatre name filter (partial match; repeat to add more) |
| `/theatre remove <n> <name>` | Remove a theatre filter |
| `/theatre clear <n>` | Clear theatre filter (watch all theatres) |
| `/set <n> languages <list>` | Filter by comma-separated languages (or `clear`) |
| `/set <n> formats <list>` | Filter by comma-separated formats, e.g. `IMAX, 3D` (or `clear`) |
| `/set <n> dates <list>` | Filter by dates, e.g. `2026-12-19, 2026-12-20` (or `clear`) |
| `/set <n> seats <count>` | Set minimum available seats threshold |
| `/set <n> seatalert <count\|off>` | Alert when a show or price tier gains at least `<count>` seats (`off` disables) |
| `/add <movie> @ <city>` | Add a new movie watch |
| `/remove <n>` | Remove watch `n` |
| `/pause` · `/resume` | Pause or resume polling |
| `/check` | Trigger an immediate check |
| `/interval <seconds>` | Change polling interval (minimum `30` seconds) |
| `/help` | Show all commands |

> **Note on persistence:** `config.yaml` seeds the watches on the first run. Any changes made through Telegram are saved to `runtime.json` (next to `state_file`) and persist across restarts. Delete `runtime.json` to reload from `config.yaml`.

---

## Configuration

### `config.yaml`

```yaml
settings:
  interval_seconds: 180      # check every 3 minutes
  jitter_seconds: 15
  state_file: state.json
  alert_after_failures: 3

notifiers:
  - type: telegram           # requires TELEGRAM_BOT_TOKEN & TELEGRAM_CHAT_ID in .env
  # - type: ntfy             # requires NTFY_TOPIC in .env
  # - type: discord          # requires DISCORD_WEBHOOK_URL in .env
  # - type: console          # print alerts to stdout

watches:
  - name: Dune at my theatres
    movie: "Dune Part Three"
    city: chennai
    providers: [district]
    theatres: ["PVR Palazzo", "AGS Villivakkam"]   # partial, case-insensitive; [] = any
    dates: []                                      # e.g. ["2026-12-19"]; [] = any
    languages: []                                  # e.g. [Tamil]; [] = any
    formats: []                                    # e.g. [IMAX, 3D]; [] = any
    min_seats: 2
    seat_alert: 5                                  # 0 = off
```

### CLI Commands

- `ticketwatch find --movie "<name>" --city <city> [--provider district|bookmyshow]`
- `ticketwatch once [-c config.yaml] [--state state.json] [--dry-run] [--baseline]`
- `ticketwatch run [-c config.yaml] [--state state.json]`
- `ticketwatch test-notify [-c config.yaml]`

---

## Deployment

| Environment | Setup |
|---|---|
| **Windows PC** | Double-click `start.bat` (or run `ticketwatch run`), stop with `stop.bat` |
| **Docker / VPS / Pi** | Build with `Dockerfile`, mount `/data` containing `config.yaml` (`state_file: /data/state.json`), and pass `.env` variables |
| **Railway** | Deploy the `Dockerfile` with a persistent `/data` volume and Telegram environment variables |
| **GitHub Actions** | Manual workflow provided at `.github/workflows/watch.yml` (cloud runner IPs may be blocked by ticket sites) |

---

## Project Structure

```text
src/ticketwatch/
  cli.py           # CLI entry points (find, once, run, test-notify)
  runner.py        # Polling loop, failure alerts, notifier wiring
  bot.py           # Telegram bot command handler
  config.py        # YAML & .env loading
  runtime.py       # RuntimeStore persistence (runtime.json)
  state.py         # Seen-show & seat-count state tracking (state.json)
  providers/       # Site scrapers (district, bookmyshow)
  notifiers/       # Alert backends (telegram, ntfy, discord, console)
tests/             # Unit tests
```

Run tests locally:

```bash
pip install -e ".[dev]"
pytest
```

---

## Provider Notes & Limitations

- **District (`district`)**: Actively works for theatre discovery, showtimes, and per-tier seat counts.
- **BookMyShow (`bookmyshow`)**: A parser module is included in `src/ticketwatch/providers/bookmyshow.py`, but BookMyShow currently blocks standard Python HTTP clients with HTTP `403` (TLS fingerprinting). `ticketwatch` does not spoof browser TLS fingerprints or use proxy bypasses.
- **Rate limits & terms**: Keep polling intervals respectful (default `180s`, minimum `30s` via `/interval`). This tool is strictly for personal availability notifications — it never logs in or books tickets.

---

## License

MIT — see [LICENSE](LICENSE).
