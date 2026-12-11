# Experiment Design Specification v2: City Driver — Gig-Driver Trip Choice Platform

> This document is the experiment specification for [City Driver](../README.md), a browser-based research instrument for studying fare framing effects on gig-driver trip choices. For setup instructions and game overview, see the [README](../README.md).

> **Game version vs experiment version.** City Driver ships as a static front-end game. This specification describes both the current game-version behaviour and the planned experiment-version additions. Where the two differ — data logging, order assignment, trip reproducibility — the distinction is marked explicitly. Sections labelled **(experiment version)** describe features that require a server-side backend not yet built.

## Overview

Three browser-based game modes study how Indian ride-hailing drivers choose trips under different fare-presentation conditions. All three modes share one codebase and are identical in map, trip generation, timing, and mechanics. The difference is how the fare is presented on the offer card. In Negotiated Fare mode, a subset of offers are genuinely discounted to map driver acceptance thresholds:

| Mode | Offer card shows | Psychological frame |
|------|-----------------|---------------------|
| **Flat Fare** | ₹266 | Neutral baseline |
| **Fare + Tip** | ₹194 + ₹72 tip | Gain — "I'm getting extra" |
| **Negotiated Fare** | App fare: ~~₹332~~ → ₹266 offered (pure framing) | Loss — "I'm losing what I deserve" |

The overview table shows a pure-framing example for Negotiated Fare, where the offered amount (₹266) equals the flat fare. The [Mode 3 section](#mode-3-negotiated-fare-loss-framing--acceptance-threshold-experiment) also illustrates the genuine-discount variant (e.g., App fare: ~~₹266~~ → ₹200 offered), where the driver receives less. In Flat Fare and Fare + Tip modes, the total fare is identical (₹266 = ₹194 + ₹72). In Negotiated Fare mode, approximately 70% of offers are pure-framing and approximately 30% are genuine discounts.

Each mode is a driving shift with a **five-minute game clock**. Accepting trips consumes game-clock time proportional to trip length and congestion; a typical shift ends in two to three minutes of real time because trip costs consume the budget faster than real time passes. The player sees a city map with a hexagonal demand heat map, receives trip offers every few seconds, and slides to accept. The goal: earn as much as possible before the shift ends.

A hidden simulated clock maps game-clock time onto roughly ten hours of city driving, advancing both in real time and when trips are completed. The simulated clock drives congestion patterns and demand zone shifts. The player sees the game-clock countdown as the primary timer, with the simulated time shown in parentheses (e.g., "4:27 (9h 38m) left").

---

## Research Questions

**RQ1 (Flat Fare mode).** What factors drive Indian gig-driver trip acceptance — fare, trip distance, pickup distance, demand zone, congestion-adjusted time cost, or time pressure (remaining shift)?

**RQ2 (Flat Fare vs Fare + Tip).** Does labelling part of the fare as a "tip" change driver acceptance behaviour for otherwise identical total amounts?

**RQ3 (Flat Fare vs Negotiated Fare).** Does showing a higher reference fare ("App fare") alongside a lower offered fare change acceptance, even when the offered amount equals what flat fare mode would show?

**RQ4 (Negotiated Fare — acceptance curve).** At what discount from the reference fare do drivers start rejecting offers on principle? How does this "dignity floor" shift with time pressure, demand zone, and cumulative earnings?

**RQ5 (Order effects).** Does prior experience with fair pricing (flat fare mode) make negotiation feel more exploitative — does playing flat fare first lower acceptance rates in negotiated fare mode?

### Policy Relevance

These questions inform specific policy debates in India:

**Minimum fare regulations.** RQ4 maps the threshold below which drivers accept under economic pressure but not genuine willingness — evidence for fare floors under [Article 21](https://indiankanoon.org/doc/1199182/) (right to life with dignity).

**Surge pricing caps.** The flat fare mode's acceptance pattern across fare tiers maps the upper bound — the premium at which drivers become selective.

**Fare transparency requirements.** RQ3 tests whether showing "what you could have earned" is itself a mechanism that affects driver behaviour — relevant to [Karnataka's algorithmic transparency provisions](https://prsindia.org/bills/states/karnataka-platform-based-gig-workers-social-security-and-welfare-bill-2024).

**Dark pattern enforcement.** RQ2 provides controlled evidence on tip-framing effects, relevant to the [Central Consumer Protection Authority's (CCPA) actions against Ola and Rapido](https://www.medianama.com/2026/11/223-ccpa-fines-ola-pre-service-toll/) for manipulative pricing dark patterns.

**Indian Federation of App-based Transport Workers (IFAT) v. Union of India.** The pending Public Interest Litigation (PIL), WP(C) 1068/2021, by approximately 35,000 app-based transport workers invokes Articles 14, 21, and 23. Experimental evidence on how fare mechanics affect driver dignity perceptions is directly relevant to this litigation.

---

## Scientific Grounding

This experiment addresses gaps in the published literature on ride-hailing driver behaviour.

No quantitative stated-preference study on Indian ride-hailing drivers has been published. Published stated-preference studies on ride-hailing drivers have used US and Dutch samples ([Ashkrof et al., 2021](https://arxiv.org/abs/2107.07864)), US samples ([Tu et al., 2024](https://arxiv.org/abs/2402.01650)), or European platform workers in Germany, Italy, and Poland ([Kowalik et al., 2026](https://ibs.org.pl/wp-content/uploads/2026/07/Preferences_social_protection_platform_workers_IBS_WP05-2026.pdf)). The absence of Indian data is consequential, because the Indian ride-hailing market differs from these in structure: multiple platforms compete on fare models, negotiated fares persist through InDrive and auto-rickshaw markets, and regulatory frameworks are still forming.

No gamified ride-hailing negotiation experiment has been published. Browser-based ultimatum games exist ([Reinecke & Gajos, 2015, LabintheWild](https://dl.acm.org/doi/10.1145/2675133.2675246)) and oTree is the standard platform for behavioural experiments, but neither has been adapted to a ride-hailing fare negotiation context where time pressure interacts with fare evaluation.

No controlled test of fare-versus-tip framing on the provider side exists. [Ashkrof et al. (2021)](https://arxiv.org/abs/2107.07864) found that ride-sourcing drivers in the US and Netherlands valued a guaranteed tip and surge-pricing income more highly than the base trip fare in a stated-preference experiment, but tip framing was one of many simultaneously varied attributes, not an isolated test. City Driver isolates the tip-framing effect by holding all other trip characteristics constant.

No experiment has mapped driver acceptance thresholds as a function of discount from reference fare. A meta-analysis of 37 papers with 75 results found average ultimatum game offers at approximately 40% of the pie with a 16% rejection rate ([Oosterbeek et al., 2004](https://doi.org/10.1023/B:EXEC.0000026978.14316.74)). However, [Andersen et al. (2011)](https://doi.org/10.1257/aer.101.7.3427) found that rejection rates approach zero at high stakes (up to a little over a year's income, conducted in rural India). Acceptance under economic necessity does not signal satisfaction; a driver who accepts a discounted fare to avoid earning nothing may still experience that acceptance as a loss of dignity.

A supporting finding grounds this dignity dimension: a one-standard-deviation increase in workplace dignity is valued at 6–8% of wages, with an elasticity of substitution of approximately 0.35 between wages and workplace amenities — meaning money only partially compensates for non-wage losses such as dignity ([Dube, Naidu & Reich, 2022, National Bureau of Economic Research (NBER) Working Paper 30441](https://www.nber.org/papers/w30441)).

---

## Game Mechanics

### The Core Loop

```
SHIFT STARTS (game clock: 5:00, earnings: ₹0, simulated time: random 6 AM–10 PM)
  ↓
CLOCKS ADVANCE (game clock ticks in real time; simulated clock maps game time to ~10 hours)
  ↓
OFFER ARRIVES (every 3–8 seconds, varies by demand zone)
  → Map shows: blue dot (you), green pin (pickup), red pin (drop-off), road-following routes
  → Card shows: fare (mode-dependent), distance, time cost as game-clock seconds and simulated minutes
  ↓
PLAYER DECIDES (slide green slider to accept, or let it expire in 15 seconds)
  ↓
IF ACCEPTED:
  → Earnings += fare
  → Game clock -= time cost (congestion-adjusted)
  → Simulated clock advances by equivalent simulated minutes
  → Position moves to drop-off
  → Flash: "+₹266 · −22s (45 min)"
  → Next offer after wait interval
  ↓
IF EXPIRED:
  → Position stays
  → Next offer after wait interval
  ↓
REPEAT until game clock reaches 0:00
  ↓
RESULTS SCREEN → total earnings, trips, acceptance rate, ₹/hour, total distance
```

### Offer Card by Mode

**Flat Fare** (example: 10 km trip, 2 km pickup, evening rush 1.5×):
```
  Pickup · 4 min away
  Drop-off · Busy area

  ₹266
  📏 10 km · ⏱ ~22s (45 min)

  [====== Slide to accept ======]
```

**Fare + Tip** (same trip, tip = 27% of total):
```
  Pickup · 4 min away
  Drop-off · Busy area

  ₹194 + ₹72 tip
  📏 10 km · ⏱ ~22s (45 min)

  [====== Slide to accept ======]
```

**Negotiated Fare** (same trip, genuine 25% discount):
```
  Pickup · 4 min away
  Drop-off · Busy area

  App fare: ₹266  →  ₹200 offered
  📏 10 km · ⏱ ~22s (45 min)

  [====== Slide to accept ======]
```

### Time Cost Display

The offer card shows time cost in two units: game-clock seconds and simulated minutes (e.g., "⏱ ~22s (45 min)"). The game-clock seconds are what the player manages — they deplete the shift timer directly. The simulated minutes provide realistic context — a 10 km trip in evening rush traffic takes roughly 45 minutes in Indian metro traffic (TomTom Traffic Index 2025).

The time cost is computed from trip distance plus pickup distance, divided by the distance-dependent average speed, and multiplied by the congestion factor at the current simulated time of day. The player sees both the cost and its realistic interpretation but not the underlying speed or multiplier; they learn through experience that some trips cost more shift time than others.

---

## Simulated Time and Congestion Model

### Compressed Shift Simulation

The game compresses a 10-hour driving shift into a five-minute game-clock budget:

- 1 game-clock second equals 2 simulated minutes (conversion: `simHours × 60 / shift` = 10 × 60 / 300 = 2).
- The simulated clock starts at a random time between 6:00 AM and 10:00 PM.
- The simulated clock advances both in real time (during offer viewing and waiting) and in proportion to trip cost (when a trip is accepted).
- The player sees the game-clock countdown as the primary number, with the simulated time in parentheses: "4:27 (9h 38m) left."
- Because trip acceptance advances the simulated clock, a session that accepts many long trips will progress through more of the simulated day than one that rejects most offers.

### Congestion Model (Generic Indian Metro)

The congestion multiplier scales trip duration by simulated time of day. Multipliers are calibrated against TomTom Traffic Index 2025 data for Indian cities (Bengaluru 16.6 km/h average, Delhi 20.8–25.5 km/h, Mumbai 17.6 km/h, Chennai ~16 km/h):

| Simulated Time | Period | Multiplier |
|----------------|--------|------------|
| 0:00–6:00 | Night | 0.7× |
| 6:00–7:30 | Early morning | 0.8× |
| 7:30–10:00 | Morning rush | 1.3× |
| 10:00–16:00 | Midday | 1.0× |
| 16:00–17:00 | Pre-evening | 1.1× |
| 17:00–20:00 | Evening rush | 1.5× |
| 20:00–22:00 | Late evening | 0.9× |
| 22:00–0:00 | Night | 0.7× |

### Speed Model (Generic Indian Metro)

Average driving speed varies by total trip distance (trip + pickup), reflecting the mix of surface roads, arterials, and flyovers:

| Total road distance | Average speed | Rationale |
|--------------------|---------------|-----------|
| ≤ 8 km | 20 km/h | Surface roads, signals, intersections |
| 8–18 km | 24 km/h | Mix of surface roads and arterials |
| > 18 km | 28 km/h | Arterials, flyovers, ring roads |

Time cost formula:
```
total_km = trip_km + pickup_km
base_speed = speed_lookup(total_km)
simulated_minutes = round(total_km / base_speed × 60 × congestion_multiplier)
game_clock_seconds = round(simulated_minutes / 2)
```

Example: a 10 km trip with 2 km pickup (12 km total, speed tier: 24 km/h) at evening rush (1.5×): simulated_minutes = round(12/24 × 60 × 1.5) = **45 simulated minutes**, game_clock_seconds = round(45/2) = **22 game-clock seconds**. At night (0.7×): simulated_minutes = round(12/24 × 60 × 0.7) = **21 simulated minutes**, game_clock_seconds = **10 seconds**.

### Dynamic Demand Zones

The hexagonal heat map shifts with simulated time of day. The demand noise function rotates based on the simulated clock, producing patterns that approximate real urban demand:

- **Morning (6:00–10:00):** Residential areas hot (commuters heading to work).
- **Midday (10:00–16:00):** Distributed demand, commercial areas warm.
- **Pre-evening (16:00–17:00):** Transition — office areas warming.
- **Evening (17:00–20:00):** IT corridors and office areas hot (return commute).
- **Late evening (20:00–22:00):** Entertainment and nightlife areas hot.
- **Night (22:00–6:00):** Airport hot, city cold.

The hex grid rebuilds every 15 real seconds, so the demand overlay visibly shifts during a session. Each city's coordinates produce a unique demand pattern through a deterministic seed derived from the city's latitude and longitude.

### Demand-Dependent Offer Interval

Offer arrival rate varies by the player's current demand zone:

| Zone | Wait between offers |
|------|-------------------|
| Hot (red) | 3 seconds |
| Warm (yellow) | 5 seconds |
| Cold (grey) | 8 seconds |

Positioning in busy areas produces faster offers, making demand-zone awareness a genuine strategic factor.

---

## The Three Modes

### Mode 1: Flat Fare (Baseline — Trip Choice Experiment)

The offer card displays a single fare amount:
```
₹266
📏 10 km · ⏱ ~22s (45 min)
```

This mode generates the trip-choice dataset. Every accept/reject decision is a data point with the offer's fare, distance, pickup distance, demand zone, congestion-adjusted time cost, remaining shift time, and accumulated earnings as covariates.

Fare formula:
```
fare = max(₹110, ₹110 + max(0, distance_km - 4) × ₹26)
```

The single fare formula is calibrated between Karnataka Transport Department's regulated rates for vehicles under ₹10 lakh (₹100 base, ₹24/km) and ₹10–15 lakh vehicles (₹115 base, ₹28/km). All offers at a given distance produce the same fare, eliminating random fare variation as a confound.

| Distance | Fare | Effective ₹/km |
|----------|------|---------------|
| 2 km | ₹110 | ₹55/km |
| 5 km | ₹136 | ₹27/km |
| 10 km | ₹266 | ₹27/km |
| 15 km | ₹396 | ₹26/km |
| 20 km | ₹526 | ₹26/km |
| 26 km | ₹682 | ₹26/km |

Minimum fare: ₹110. The fare range extends from ₹110 (minimum) to approximately ₹682 (26 km, the longest trip distance).

### Mode 2: Fare + Tip (Gain Framing Experiment)

The same total fare is split into base and tip:
```
₹194 + ₹72 tip
📏 10 km · ⏱ ~22s (45 min)
```

The total is identical to flat fare mode (₹266 = ₹194 + ₹72). The tip proportion varies randomly across offers (15–45% of total). All other trip characteristics — distance, time cost, demand zone — are drawn from the same distributions.

### Mode 3: Negotiated Fare (Loss Framing / Acceptance Threshold Experiment)

The player sees the platform's calculated fare crossed out, with a lower "offered" amount:
```
App fare: ₹266  →  ₹200 offered
📏 10 km · ⏱ ~22s (45 min)
```

The player can accept or let it expire. There is no counter-offer mechanic; the player reveals their threshold through accept/reject decisions.

**Mixed discount types.** The negotiated mode generates two types of offers:

1. **Pure framing offers (~70% of offers).** The offered amount equals the flat-fare amount. The reference fare is inflated 15–30% above it (hardcoded in the game version; a future config parameter would make this researcher-adjustable).
   - Example: Flat fare would show ₹266. Negotiated shows "App fare: ₹332 → ₹266 offered."
   - The driver gets the same money as flat fare but sees a "loss" of ₹66.
   - Isolates the framing effect: does seeing what you "lost" change behaviour when actual earnings are identical?

2. **Genuine discount offers (~30% of offers).** The offered amount is less than what flat fare would show. The reference fare equals the flat fare amount.
   - Example: Flat fare would show ₹266. Negotiated shows "App fare: ₹266 → ₹200 offered."
   - Discount levels: 5%, 10%, 15%, 20%, 25%, 30%, 35%, 40%, 45% (9 discrete levels, configurable weights).
   - Maps the acceptance curve: at what discount does acceptance drop off? This inflection point is the "dignity floor" — the threshold below which drivers reject on principle rather than economic calculation.

The player cannot distinguish between the two types. The data log records `ref_fare`, `offered_fare`, `flat_fare_equiv`, and `discount_type` for each offer. In Negotiated Fare mode, `discount_type` is either `framing` or `genuine`; in Flat Fare and Fare + Tip modes, it is `none`.

**Same trip distributions across modes.** All three modes generate offers from the same probability distributions (distance tiers, fare formula, demand zones). In the game version, trip generation uses `Math.random()` and trips are not reproducible across modes. **(Experiment version)** Trip sequences will be seeded by session ID to ensure reproducibility, while remaining re-randomised per mode to prevent memorisation.

**Game vs experiment versions:**
- **Game version:** Discount weights are uniform across the full 5–45% range. Monte Carlo optimisation may later concentrate offers around the inflection point to maximise gameplay tension.
- **Experiment version:** Researcher-specified discount weights (uniform or targeted). Within-subjects (same player, multiple runs with different distributions) or between-subjects (different pools) as the researcher chooses.

---

## Order Randomisation

In experiment mode (`?modes=all`), each player completes all three modes. The six possible orderings are:

| Order | Sequence |
|-------|----------|
| 1 | Flat → Tip → Negotiated |
| 2 | Flat → Negotiated → Tip |
| 3 | Tip → Flat → Negotiated |
| 4 | Tip → Negotiated → Flat |
| 5 | Negotiated → Flat → Tip |
| 6 | Negotiated → Tip → Flat |

**Game version.** Order is assigned by Fisher-Yates shuffle using `Math.random()`. Each decision record includes a `mode_position` field (1, 2, or 3), from which the full sequence can be reconstructed. This produces approximately balanced allocation at scale but does not guarantee equal cell sizes.

**(Experiment version).** Order will be assigned deterministically by hashing the session ID (mod 6), ensuring exactly balanced allocation across all six permutations at any sample size divisible by six. The full order string (e.g., `flat-tip-negotiated`) will be logged as a per-session field.

**Hypothesis.** Players who experience flat fare first will show lower acceptance rates in the negotiated mode than players who encounter negotiated mode first. This would demonstrate that exposure to "fair" pricing raises the dignity floor — a finding directly relevant to Article 21 policy arguments.

---

## Fare Parameters (Indian Metro-Calibrated)

| Parameter | Value | Source / Rationale |
|-----------|-------|--------------------|
| Shift duration | 300 game-clock seconds | Design choice — compresses ~10 simulated hours |
| Simulated shift | 10 hours (random start 6 AM–10 PM) | 1 game-clock second = 2 simulated minutes |
| Offer expiry | 15 seconds | Design choice within 10–20 second range reported across platforms |
| Base fare | ₹110 for first 4 km | Between Karnataka regulated rates for under-₹10L (₹100) and ₹10–15L (₹115) vehicles |
| Per-km rate | ₹26/km after 4 km | Between regulated ₹24/km and ₹28/km |
| Minimum fare | ₹110 | Matches base fare |
| Speed model | 20 / 24 / 28 km/h by trip distance | TomTom Traffic Index 2025 cross-city calibration |
| Congestion range | 0.7×–1.5× | Evening rush 1.5× produces ~13 km/h (matches Bengaluru) |
| Tip range | 15–45% of total fare | Varies per offer |
| Negotiation discount range | 5–45% of reference fare | 9 discrete levels, configurable weights |
| Framing ratio | 70% pure framing, 30% genuine discount | Configurable via `neg.framingRatio` |

### Distance Tiers

| Tier | Trip distance | Pickup distance |
|------|--------------|-----------------|
| Short | 2–6 km | 1–2 km |
| Medium | 6–15 km | 1–3 km |
| Long | 15–26 km | 2–5 km |

Distance tiers are continuous (no gaps). Each tier is selected with equal probability (⅓ each). The `picks` values are inputs to a scaling function in the code (`× 0.3`), not raw km — actual pickup target radii are approximately [0.3–0.6], [0.3–0.9], and [0.6–1.5] km, reflecting platform dispatch proximity. The displayed `pickup_km` in the data log is the haversine distance computed from the generated map positions.

---

## Data Collected

### Per Decision (Logged Every Offer)

The game version logs every offer to `localStorage` under the key `citydriver_v2`. Each entry records 28 fields:

| Field | Type | Description |
|-------|------|-------------|
| `session_id` | string | Unique player session |
| `mode` | enum | `flat`, `tip`, `negotiated` |
| `mode_position` | int | 1, 2, or 3 (position this mode was played in) |
| `city` | string | Selected city |
| `offer_number` | int | Sequential offer within this mode |
| `accepted` | boolean | Did the player accept? |
| `response_time_ms` | int | Time from offer appearance to decision |
| `slider_max` | float | Maximum slider displacement (0–1) |
| `fare_total` | int | Total fare the player receives if accepted (₹) |
| `fare_base` | int | Base component (= `fare_total` in flat; fare portion in tip; `offered_fare` in negotiated) |
| `tip_amount` | int | Tip component (0 in flat and negotiated; tip amount in tip mode) |
| `ref_fare` | int | Reference fare in ₹ (0 in flat and tip; displayed "App fare" in negotiated) |
| `offered_fare` | int | Offered amount (= `fare_total` in negotiated; 0 in flat and tip) |
| `discount_pct` | float | Discount from reference (0 in flat and tip) |
| `discount_type` | enum | `none`, `framing`, `genuine` |
| `flat_fare_equiv` | int | What flat fare mode would show for this trip (logged in all modes) |
| `trip_km` | float | Trip distance (road-adjusted via 1.4× detour factor) |
| `pickup_km` | float | Pickup dead miles (road-adjusted) |
| `pickup_min` | int | Estimated pickup time in minutes |
| `time_cost_sec` | int | Congestion-adjusted game-clock time cost |
| `fare_tier` | enum | `lo`, `st`, `hi` |
| `dropoff_demand` | enum | `hot`, `warm`, `cold` |
| `origin_demand` | enum | `hot`, `warm`, `cold` — demand at current player position |
| `sim_time` | string | Simulated time of day (HH:MM) |
| `congestion_mult` | float | Congestion multiplier at time of offer |
| `time_remaining_sec` | int | Game-clock time remaining when offer appeared |
| `earnings_so_far` | int | Cumulative earnings at time of offer |
| `trips_so_far` | int | Trips accepted so far in this mode |

### Per Session (Experiment Version)

The game version logs per-round summaries (mode, earnings, trips, acceptance rate) to `localStorage` but does not log per-session metadata. The experiment version is planned to log the following per-session fields server-side:

| Field | Type | Description |
|-------|------|-------------|
| `session_id` | string | Unique session |
| `mode_order` | string | Full sequence, e.g., `flat-tip-negotiated` |
| `city` | string | Selected city |
| `per_mode_earnings` | object | `{flat: ₹, tip: ₹, negotiated: ₹}` |
| `per_mode_acceptance` | object | `{flat: %, tip: %, negotiated: %}` |
| `per_mode_offers_seen` | object | `{flat: n, tip: n, negotiated: n}` |
| `device_type` | string | Mobile / desktop |
| `screen_width` | int | Viewport width |
| `timestamp` | datetime | Session start time (UTC) |
| `sim_start_time` | string | Simulated shift start (HH:MM) |

### Post-Game Survey (Experiment Version)

Shown after all three modes, before final results:

**Demographics:**
- Are you a ride-hailing driver? (Yes / No)
- Which platforms? (Ola / Uber / Rapido / Namma Yatri / InDrive / Other)
- How long driving? (< 6 months / 6–12 months / 1–3 years / 3+ years)
- City, Vehicle type, Full-time or part-time?

**Fairness perception (adapted from [Colquitt, 2001](https://doi.org/10.1037/0021-9010.86.3.386)):**
- "The fares offered in [mode name] were fair" (1–5 Likert, asked per mode)
- "I felt I had a say in the pricing" (1–5 Likert, asked per mode)
- "I felt respected as a driver in [mode name]" (1–5 Likert, asked per mode)

**Dignity perception (adapted from [Thomas & Lucas, 2019](https://doi.org/10.1177/1059601118807784)):**
- "Playing [mode name] made me feel valued" (1–5 Likert, asked per mode)
- "In [mode name], I felt I was being taken advantage of" (1–5 Likert, reverse-scored, asked per mode)

Note: In the game UI, modes are presented as numbered rounds ("Round 1", "Round 2", "Round 3") without revealing the mode names. The survey uses the same round numbering the player experienced.

---

## Analysis Plan

### RQ1: What Drives Trip Acceptance?

**Method:** Mixed logistic regression on flat fare mode data with player random intercepts.

```
P(accepted) = logit(β₁·fare_total + β₂·trip_km + β₃·pickup_km + β₄·time_cost_sec
                  + β₅·I(dropoff_demand="hot") + β₆·I(dropoff_demand="cold")
                  + β₇·time_remaining_sec + β₈·earnings_so_far
                  + β₉·congestion_mult + u_player)
```

`I(·)` denotes indicator (dummy) coding. `origin_demand` can be added as a secondary predictor to test whether the driver's current zone (not just the destination's) affects decisions.

### RQ2: Does Tip Framing Change Acceptance?

**Method:** Paired comparison of acceptance rates between flat fare and tip modes for the same player.

```
H₀: acceptance_rate(flat) = acceptance_rate(tip)
H₁: acceptance_rate(flat) ≠ acceptance_rate(tip)
```

Secondary: Does the framing effect vary by fare level? (Interaction model: `tip_amount × fare_total`.)

### RQ3: Does Reference Fare Anchoring Change Acceptance?

**Method:** Compare acceptance of pure-framing offers in negotiated mode (where offered amount = flat fare amount) against flat fare mode.

```
H₀: acceptance_rate(flat) = acceptance_rate(negotiated, framing-only offers)
H₁: acceptance_rate(flat) ≠ acceptance_rate(negotiated, framing-only offers)
```

A significant difference indicates that the act of showing "what you could have earned" changes behaviour, even when actual earnings are identical.

### RQ4: Where Is the Dignity Floor?

**Method:** Plot acceptance rate against discount level for genuine-discount offers. Fit a logistic curve to identify the inflection point.

```
P(accepted) = logit(β₁·discount_pct + β₂·time_remaining_sec + β₃·earnings_so_far
                  + β₄·I(dropoff_demand="hot") + β₅·discount_pct × time_remaining_sec
                  + u_player)
```

The interaction term `discount_pct × time_remaining_sec` tests whether the dignity floor drops under time pressure — do drivers accept deeper discounts when shift time is running out?

### RQ5: Order Effects

**Method:** Include `mode_position` and a derived indicator `played_flat_first` (= 1 if flat fare was in position 1) as covariates.

```
P(accepted | mode="negotiated") = logit(... + β_order · played_flat_first + ...)
```

If `β_order` is significantly negative, exposure to fair pricing raises the dignity floor.

### Statistical Power

Based on published ultimatum game and DCE studies:

| Effect | Per-condition N | Power |
|--------|----------------|-------|
| Tip framing (within-subjects, ±5%) | 75 | 87% |
| Negotiation acceptance curve | 150–200 per pool | 90%+ |
| Order effects (6 permutations) | 50 per permutation | Exploratory |

**Target:** 300 participants for the experiment version (each plays all 3 modes), yielding approximately 50 per order permutation. For the game version: no minimum (data is exploratory). If recruitment is limited to 200, order effects become underpowered (approximately 33 per permutation) and should be treated as exploratory only.

---

## Config Layer

The game and experiment versions share one codebase. A config object (`C`) at the top of the game script controls all tunable parameters:

```javascript
var C = {
  // Shift
  shift: 300,                    // game-clock seconds (5-minute budget)
  simHours: 10,                  // simulated shift length in hours
  simStartRange: [6, 22],        // random start hour (6 AM–10 PM)

  // Offers
  offerExpiry: 15,               // seconds before an offer expires
  gapByDemand: {hot: 3, warm: 5, cold: 8},  // seconds between offers by zone

  // Fare (single tier, between Ola Mini and Prime Sedan)
  fmin: 110,                     // minimum fare in ₹
  fare: {b: 110, bk: 4, p: 26}, // ₹110 base (first 4 km), ₹26/km after

  // Distance
  dists: [[2,6], [6,15], [15,26]],   // trip distance tiers (km, continuous)
  picks: [[1,2], [1,3], [2,5]],      // pickup distance tiers (km, matched)

  // Speed and congestion (TomTom Traffic Index 2025-calibrated)
  speeds: [                      // average km/h by total road distance
    {d: 8, s: 20},              // short: surface roads, 20 km/h
    {d: 18, s: 24},             // medium: surface + arterials, 24 km/h
    {d: 999, s: 28}             // long: arterials + flyovers, 28 km/h
  ],
  congestion: [                  // multiplier by simulated hour
    {h: 0, m: 0.7}, {h: 6, m: 0.8}, {h: 7.5, m: 1.3}, {h: 10, m: 1.0},
    {h: 16, m: 1.1}, {h: 17, m: 1.5}, {h: 20, m: 0.9}, {h: 22, m: 0.7}
  ],

  // Tip mode
  tipRange: [0.15, 0.45],        // tip as proportion of total fare

  // Negotiated mode
  neg: {
    discounts: [0.05, 0.10, 0.15, 0.20, 0.25, 0.30, 0.35, 0.40, 0.45],
    weights: [1, 1, 1, 1, 1, 1, 1, 1, 1],  // uniform for experiment
    framingRatio: 0.7,            // 70% pure-framing, 30% genuine discount
    refLabel: "App fare"          // label on the reference fare
  },

  // Map
  hSize: 0.007, hRings: 7, zoom: 13,
  cities: { bengaluru: [12.9716, 77.5946], mumbai: [19.076, 72.8777], ... }
};
```

**Game version** overrides: discount weights may be optimised to concentrate offers around the acceptance inflection point for competitive gameplay.

**Experiment version** overrides: researcher-specified discount weights (uniform or targeted), deterministic order assignment via session-ID hashing, server-side data endpoint, target N=300.

---

## Versions

### Game Version (GitHub Pages)

- Static HTML/CSS/JS. No backend.
- All game logic runs client-side.
- Data logged to `localStorage` per round.
- Uniform discount weights across the full 5–45% range.
- City dropdown with 15 Indian cities, generic congestion model.
- Order assignment by random shuffle.
- Purpose: validate mechanics, gather exploratory data, showcase the concept.
- Open source on GitHub.

### Experiment Version (Planned)

- Same game engine. Adds server-side backend (REST API or Firebase).
- Decision-level data sent to server in real time.
- Per-session metadata logged (mode order, device type, viewport, timestamps).
- Post-game survey (demographics + fairness/dignity perception scales).
- Mode order assigned deterministically by session-ID hash (mod 6).
- Trip sequences seeded by session ID for reproducibility.
- Researcher-configurable discount weights and framing ratio.
- Incentive-compatible: top earners receive ₹200–500 via Unified Payments Interface (UPI).
- Target: 300 drivers recruited through driver communities and unions (approximately 50 per order permutation).
- Ethics: informed consent in Kannada/Hindi/English; Institutional Review Board (IRB) approval before deployment.
- City locked to Bengaluru with city-specific congestion data.

---

## Novelty and Contribution

| Contribution | Why it is new |
|-------------|-------------|
| First quantitative stated-preference study on Indian ride-hailing drivers | Published stated-preference studies cover US, Netherlands, and select EU countries only |
| First gamified ride-hailing negotiation experiment | No published precedent found |
| First controlled test of fare-vs-tip framing (provider side) | Ola CCPA finding was observational |
| First experimental mapping of driver "dignity floor" | Ultimatum game thresholds not previously tested in gig-economy context |
| Connects platform pricing to Article 21 | No court has applied Article 21 to fare-setting; experimental evidence fills this gap |
| Compressed-shift congestion simulation | Novel approach to ecological validity in browser-based experiments |
| Three-mode framing spectrum (neutral → gain → loss) | Tests the full psychological range of fare presentation in one platform |

**Target journals:** [Transportation Research Part A: Policy and Practice](https://www.sciencedirect.com/journal/transportation-research-part-a-policy-and-practice), [Transportation Research Part C: Emerging Technologies](https://www.sciencedirect.com/journal/transportation-research-part-c-emerging-technologies), [Journal of Economic Behavior & Organization](https://www.sciencedirect.com/journal/journal-of-economic-behavior-and-organization), or [Games and Economic Behavior](https://www.sciencedirect.com/journal/games-and-economic-behavior).

---

## References

- Andersen, S., Ertaç, S., Gneezy, U., Hoffman, M. & List, J.A. (2011). Stakes matter in ultimatum games. *American Economic Review*, 101(7), 3427–3439. [DOI](https://doi.org/10.1257/aer.101.7.3427)
- Ashkrof, P., Correia, G.H.A., Cats, O. & van Arem, B. (2021). Ride acceptance behaviour of ride-sourcing drivers. [arXiv](https://arxiv.org/abs/2107.07864)
- Colquitt, J.A. (2001). On the dimensionality of organizational justice. *Journal of Applied Psychology*, 86(3), 386–400. [DOI](https://doi.org/10.1037/0021-9010.86.3.386)
- Dube, A., Naidu, S. & Reich, A.D. (2022). Power and dignity in the low-wage labor market: Theory and evidence from Walmart workers. NBER Working Paper 30441. [NBER](https://www.nber.org/papers/w30441)
- Kowalik, Z., Lewandowski, P., Pompei, F., Stichnoth, H., Szymczak, W. & Thil, L. (2026). Entry motivations shape preferences for social protection among platform workers. IBS Working Paper 05/2026. [PDF](https://ibs.org.pl/wp-content/uploads/2026/07/Preferences_social_protection_platform_workers_IBS_WP05-2026.pdf)
- Oosterbeek, H., Sloof, R. & van de Kuilen, G. (2004). Cultural differences in ultimatum game experiments: Evidence from a meta-analysis. *Experimental Economics*, 7(2), 171–188. [DOI](https://doi.org/10.1023/B:EXEC.0000026978.14316.74)
- Reinecke, K. & Gajos, K.Z. (2015). LabintheWild: Conducting large-scale online experiments with uncompensated samples. *Proceedings of the 18th ACM Conference on Computer Supported Cooperative Work & Social Computing*, 1364–1378. [ACM](https://dl.acm.org/doi/10.1145/2675133.2675246)
- Tu, Y., Khaloei, M., Khan, N.A. & MacKenzie, D. (2024). Effect of trip attributes on ridehailing driver trip request acceptance. [arXiv](https://arxiv.org/abs/2402.01650)
- Thomas, B. & Lucas, K. (2019). Development and validation of the workplace dignity scale. *Group & Organization Management*, 44(1), 100–127. [DOI](https://doi.org/10.1177/1059601118807784)
