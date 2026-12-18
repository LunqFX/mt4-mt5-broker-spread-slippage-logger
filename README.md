# MT4 & MT5 Broker Spread & Rollover Spike CSV Logger

An open-source (MIT) broker execution auditing utility for **MetaTrader 4** and **MetaTrader 5**. It continuously records live Bid/Ask spreads (in broker points and standard pips, including `$0.10 = 1 pip` for XAUUSD) into a CSV log so scalpers and prop-firm traders can measure true broker spread costs by hour of day and spot midnight rollover spikes before going live.

[![License: MIT](https://img.shields.io/badge/License-MIT-0F8A5F.svg)](LICENSE)
[![Platforms](https://img.shields.io/badge/Platforms-MT4%20%7C%20MT5%20%7C%20Node.js-0D0F12.svg)](../../releases)

---

## Why Measure Live Broker Spreads Before Deploying Any EA or Scalper

Broker marketing pages advertise "from 0.0 pips", while real accounts routinely widen 5x–15x during daily rollover (`21:00–23:00 GMT`), Asian open, or CPI/NFP news releases. A spread jump of `60` points on XAUUSD or `35` points on EURUSD can trigger stops prematurely or distort scalping expectancy.

### What This Utility Records

- **`mql5/LunqFX_Spread_Slippage_Logger.mq5`** & **`mql4/LunqFX_Spread_Slippage_Logger.mq4`**:
  - Strictly read-only chart indicator (zero DLLs, zero orders, safe on every live or funded account).
  - Logs `ServerTime, Hour, Symbol, Bid, Ask, SpreadPoints, SpreadPips, Flag` every `N` seconds (default `10s`) to `MQL5/Files/LunqFX_SpreadLog_<Symbol>.csv` (or `MQL4/Files/`).
  - Appends safely across terminal restarts and displays live `Min / Avg / Max` spread plus spike count on the chart.
- **`scripts/spread_summary.mjs`**:
  - Zero-dependency Node.js CLI script that converts your recorded CSV into a clean 24-hour table showing exact low-spread session windows vs high-spread danger hours.

---

## Quick Start

1. Download `LunqFX_Spread_Slippage_Logger.mq5` (MT5) or `.mq4` (MT4) from [Releases](../../releases).
2. Copy into **File -> Open Data Folder -> `MQL5/Indicators`** (or **`MQL4/Indicators`**) and compile (`F7`).
3. Attach to XAUUSD, EURUSD, USDJPY, or NAS100 and let it record across one full 24-hour trading cycle.
4. Summarize your broker's hourly spread profile locally:
   ```bash
   node scripts/spread_summary.mjs LunqFX_SpreadLog_XAUUSD.csv
   ```

---

## Spread-Aware Trading Tools by LunqFX

Once you know your broker's quiet vs wide-spread hours, explore LunqFX tools built with explicit session windows and hard spread gates:

- **[Free MT4/MT5 Tools ($0)](https://lunqfx.com/free-indicators?utm_source=github&utm_medium=readme&utm_campaign=spread-logger):** `Quiet Hours` (live session & spread clock), `Gold Levels` (+ 10-page Playbook PDF), `NeuroLunq FX Free`, and `Arc Scalper`.
- **[SIESTA EA](https://lunqfx.com/siesta?utm_source=github&utm_medium=readme&utm_campaign=spread-logger):** `255` live closed trades published, trades strictly `16:00–18:00 GMT`, flat by `20:00 GMT` before daily rollover.
- **[NIGHT OWL EA](https://lunqfx.com/nightowl?utm_source=github&utm_medium=readme&utm_campaign=spread-logger):** `+194.8%` across `803` public live trades, Profit Factor `2.29`, 14-month public track record, hard spread filter and fixed Stop Loss.
- **[KINETIC Indicator & EA](https://lunqfx.com/kinetic?utm_source=github&utm_medium=readme&utm_campaign=spread-logger):** Volatility compression breakouts with built-in rollover-hour skip and spread gate (multi-market test results across Gold, Indices, and Forex: Portfolio PF `2.36`, `59.5%` win rate across 6 markets).

---

## License

Released under the [MIT License](LICENSE).
