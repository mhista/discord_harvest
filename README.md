# DiscordHarvest v2 — Disboard Edition

Find Discord trading and finance communities by scraping Disboard's public server directory. Built entirely in Dart with Relic as the HTTP server.

---

## Quick start

**Requirements:** Dart SDK 3.0+

```bash
cd discord_harvest
dart pub get
dart run bin/server.dart
```

Open **http://localhost:8080**

---

## How it works

Disboard (`disboard.org`) is a public Discord server listing site with thousands of servers tagged by topic. Unlike Discord's own discovery page (which requires JavaScript to render), Disboard serves full HTML — meaning it can be scraped with a standard HTTP client.

The tool:
1. Accepts one or more Disboard tags from the UI
2. Fetches each tag's listing page(s) — auto-paginating until all results are collected
3. Parses server name, description, member count, tags, and join URL from the HTML
4. Deduplicates across tags (same server listed under multiple tags only appears once)
5. Returns everything to the UI for filtering, searching, and export

---

## Preset tag groups

| Group | Tags scraped |
|-------|-------------|
| Forex | forex, forex-trading, forex-signals, forex-signal |
| Crypto | crypto, cryptocurrency, bitcoin, defi |
| Stocks | stocks, stock-market, day-trading, options-trading |
| General Trading | trading, trading-signals, signals, funded-trading |
| Gold / Commodities | xauusd, gold, commodities |
| Finance | finance, investing, investment |

You can also type any custom Disboard tag directly into the search input.

---

## Features

- One-click preset group search (Forex, Crypto, Stocks, etc.)
- Multi-tag search — comma separated, scrapes and merges all results
- Auto-pagination — collects all pages per tag automatically
- Deduplication — same server listed under multiple tags appears once
- Filter by source tag
- Keyword search across name and description
- Per-card join button, copy link button, expand description
- Copy all visible links to clipboard
- Export as CSV (name, description, join URL, source tag, member count)

---

## Project structure

```
discord_harvest/
  bin/
    server.dart         # Relic HTTP server — GET / and POST /scrape
  lib/
    scraper.dart        # DisboardScraper — HTTP fetch, DOM parsing, pagination
    template.dart       # Full UI as a Dart HTML string
  pubspec.yaml
  README.md
```

---

## API

The tool exposes a simple REST API if you want to call it programmatically:

```bash
# Single tag
curl -X POST http://localhost:8080/scrape \
  -H "Content-Type: application/json" \
  -d '{"tags": ["forex"]}'

# Multiple tags
curl -X POST http://localhost:8080/scrape \
  -H "Content-Type: application/json" \
  -d '{"tags": ["forex", "crypto", "trading"]}'
```

Response shape:
```json
{
  "success": true,
  "tag": "forex, crypto",
  "totalFound": 87,
  "pagesScraped": 5,
  "servers": [
    {
      "name": "Server Name",
      "description": "...",
      "joinUrl": "https://disboard.org/server/join/123456789",
      "memberCount": "1,234 members",
      "onlineCount": null,
      "tags": ["forex", "trading"],
      "sourceTag": "forex"
    }
  ]
}
```

---

## Deployment (VPS / server)

Compile to a self-contained native binary — no Dart SDK needed on the target machine:

```bash
dart compile exe bin/server.dart -o discord_harvest
./discord_harvest
```

Runs on port 8080. Put Nginx in front for HTTPS:

```nginx
server {
    listen 443 ssl;
    server_name yourdomain.com;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
    }
}
```

---

## Notes

- Disboard enforces a polite crawl — the scraper adds an 800ms delay between page requests to avoid rate limiting or blocks.
- The scraper sends a real browser User-Agent header to prevent 403 responses.
- Join URLs from Disboard (`disboard.org/server/join/ID`) redirect to the actual `discord.gg` invite when clicked in the browser.
- Maximum 10 tags per search request. Maximum 20 pages per tag (480 servers per tag). Both limits are configurable in `lib/scraper.dart`.
- If Disboard changes their HTML markup, update the CSS selectors in the `_parseCard` method in `lib/scraper.dart`.
