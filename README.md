# City Driver

A browser-based research instrument for studying how fare framing affects gig-driver trip choices.

**Play the game:** [vpattanaik.github.io/city-driver](https://vpattanaik.github.io/city-driver/)

## What This Is

Indian ride-hailing drivers face the same trip dozens of times a day, yet the way a platform presents the fare can change whether they accept it. City Driver isolates that effect. Three game modes generate trips from the same fare and distance distributions but frame each offer differently: a flat fare, a fare split into base and tip, and a negotiated fare that shows what the rider "would have paid" alongside a lower offer. In flat fare and tip modes, the total payout is identical; in negotiated mode, most offers (70%) match the flat fare amount while the remainder test how far below it drivers will accept. The player's job is simple: earn as much as possible before the shift ends.

Underneath the game, every accept-or-reject decision is logged with 28 covariates, from the fare breakdown and trip distance to the congestion multiplier and remaining shift time. The result is a stated-preference dataset that maps how fare framing, time pressure, and demand context interact to shape driver choices, without requiring access to proprietary platform data.

The instrument was designed to generate evidence relevant to Article 21 of the Indian Constitution (right to life with dignity), and specifically to the pending IFAT v. Union of India Public Interest Litigation (PIL), WP(C) 1068/2021, in which approximately 35,000 app-based transport workers invoke Articles 14, 21, and 23 against platform pricing practices.

## The Three Modes

### Flat Fare (Baseline)

The offer card shows a single fare amount. This mode produces the baseline trip-choice dataset: which combinations of fare, distance, pickup cost, demand zone, and time pressure lead drivers to accept or reject.

**Example:** ₹266

### Fare + Tip (Gain Framing)

The same total fare is split into a base amount and a visible tip from the rider. The tip proportion varies randomly between 15% and 45% of the total. The player receives the same money as in flat fare mode.

**Example:** ₹194 + ₹72 tip

### Negotiated Fare (Loss Framing)

The offer card shows the platform's calculated fare crossed out, with a lower "offered" amount beside it. Two types of offers appear in this mode, and the player cannot distinguish between them:

- **Pure framing (70% of offers).** The offered amount equals the flat fare amount. The reference fare is inflated 15–30% above it. The player gets the same money as flat fare but sees a loss.
- **Genuine discount (30% of offers).** The offered amount is less than what flat fare would show. Discount levels range from 5% to 45%. These offers map the acceptance curve: at what discount do drivers start rejecting on principle rather than economic calculation?

**Example (pure framing):** App fare: ~~₹332~~ → ₹266 offered
**Example (genuine discount):** App fare: ~~₹266~~ → ₹200 offered

## How to Play

Each round simulates a driving shift with a five-minute game clock. Accepting trips consumes game-clock time; a typical shift ends in two to three minutes of real time because longer trips cost more of the budget. A hidden simulated clock maps game-clock time onto roughly ten hours of city driving, with congestion patterns that shift from morning rush to midday to evening peak.

Trip offers arrive every few seconds. Each offer shows the fare, the trip distance, and the time cost in both game-clock seconds and simulated minutes. Longer trips earn more but consume more of the shift. The hexagonal heat map on the map shows rider demand: red zones produce offers faster than grey zones.

Slide the green slider right to accept a trip. Let it expire (15 seconds) to skip. When the shift timer reaches zero, the round ends and a results screen shows total earnings, trips completed, acceptance rate, effective hourly rate, and total distance driven.

The three-way toggle on the start screen selects a mode. The default position is Flat Fare. In experiment mode (`?modes=all` in the URL), the toggle is hidden and the player completes all three modes in a randomised order.

## Setup

### Requirements

- A modern web browser (Chrome, Firefox, Safari, Edge).
- A CARTO basemap API key. Get one free at [carto.com/basemaps/apikey](https://carto.com/basemaps/apikey). The free tier allows 5 million tile requests per month.

### Install and Build

1. Clone the repository.

```bash
git clone https://github.com/vpattanaik/city-driver.git
cd city-driver
```

2. Copy the environment template. Add your CARTO API key.

```bash
cp .env.example .env
```

Open `.env` in a text editor. Replace `your_carto_api_key_here` with your key.

3. Run the build script. The script reads the key from `.env` and writes `dist/index.html`.

```bash
./build.sh
```

4. Open `dist/index.html` in a browser to test.

### Deploy to GitHub Pages

The source file `index.html` contains a placeholder (`__CARTO_KEY__`) where the API key belongs. The build script replaces the placeholder with the real key. Do not commit `dist/` or `.env` to the repository. Both are excluded by `.gitignore`.

For automated deployment, store the CARTO key as a GitHub repository secret and add a workflow step that runs the same substitution:

```yaml
- name: Inject CARTO key
  run: sed "s/__CARTO_KEY__/${{ secrets.CARTO_KEY }}/g" index.html > dist/index.html
```

## Configuration

All tunable parameters live in the `C` object at the top of the game script. The game version and experiment version share one codebase. Researchers override specific values; the rest stay at their defaults.

### Shift Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `shift` | 300 | Shift duration in real seconds |
| `simHours` | 10 | Simulated shift length in hours |
| `simStartRange` | [6, 22] | Random start hour (6 AM to 10 PM) |
| `offerExpiry` | 15 | Seconds before an unanswered offer expires |

### Fare Formula

Single fare tier calibrated between Karnataka regulated rates for Ola Mini (₹100 + ₹24/km) and Prime Sedan (₹115 + ₹28/km):

| Parameter | Value |
|-----------|-------|
| Base fare | ₹110 (first 4 km) |
| Per-km rate | ₹26/km after 4 km |
| Minimum fare | ₹110 |

All offers at a given distance produce the same fare.

### Tip Mode Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `tipRange` | [0.15, 0.45] | Tip as a proportion of total fare (15–45%) |

### Negotiated Mode Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `neg.framingRatio` | 0.7 | Share of offers that are pure framing (same payout as flat fare) |
| `neg.discounts` | [0.05 ... 0.45] | Discount levels for genuine-discount offers |
| `neg.weights` | [1, 1, ...] | Relative probability weight per discount level |
| `neg.refLabel` | "App fare" | Label shown on the reference fare |

### Speed and Congestion Model

Average speed varies by total trip distance. Congestion multipliers vary by simulated time of day. Both are calibrated against TomTom Traffic Index 2025 data for Indian cities.

**Speed by distance:**

| Total road km | Speed | Rationale |
|--------------|-------|-----------|
| ≤ 8 km | 20 km/h | Surface roads |
| 8–18 km | 24 km/h | Surface + arterials |
| > 18 km | 28 km/h | Arterials + flyovers |

**Congestion by time of day:**

| Simulated Hour | Multiplier | Period |
|----------------|------------|--------|
| 0:00 | 0.7× | Night |
| 6:00 | 0.8× | Early morning |
| 7:30 | 1.3× | Morning rush |
| 10:00 | 1.0× | Midday |
| 16:00 | 1.1× | Pre-evening |
| 17:00 | 1.5× | Evening rush |
| 20:00 | 0.9× | Late evening |
| 22:00 | 0.7× | Night |

### Experiment Mode

Append `?modes=all` to the URL. This hides the mode toggle and assigns the player all three modes in a random order. The order is logged in the data.

## Data

The game logs every offer to `localStorage` under the key `citydriver_v2`. Each entry records 28 fields per decision:

- `session_id`, `mode`, `mode_position`, `city`
- `offer_number`, `accepted`, `response_time_ms`, `slider_max`
- `fare_total`, `fare_base`, `tip_amount`
- `ref_fare`, `offered_fare`, `discount_pct`, `discount_type`, `flat_fare_equiv`
- `trip_km`, `pickup_km`, `pickup_min`, `time_cost_sec`
- `fare_tier`, `dropoff_demand`, `origin_demand`
- `sim_time`, `congestion_mult`, `time_remaining_sec`
- `earnings_so_far`, `trips_so_far`

To export the data, open the browser console and run:

```javascript
JSON.parse(localStorage.getItem('citydriver_v2'))
```

The experiment version is planned to add a server-side data endpoint, a post-game survey with fairness and dignity perception scales, and incentive-compatible payouts via Unified Payments Interface (UPI).

## Research Design

The game is designed to support a within-subjects experiment in which each participant completes all three modes. In experiment mode (`?modes=all`), order is randomised across the six possible permutations. Each decision record includes a `mode_position` field (1, 2, or 3), from which the full sequence can be reconstructed. Five research questions motivate the design:

- **RQ1 (Flat Fare).** What factors drive trip acceptance: fare amount, trip distance, pickup distance, demand zone, congestion-adjusted time cost, or remaining shift time?

- **RQ2 (Flat Fare vs. Fare + Tip).** Does labelling part of the fare as a "tip" change acceptance for otherwise identical total amounts?

- **RQ3 (Flat Fare vs. Negotiated Fare).** Does showing a higher reference fare alongside a lower offered fare change acceptance, even when the offered amount equals the flat fare?

- **RQ4 (Negotiated Fare).** At what discount from the reference fare do drivers reject on principle? How does this threshold shift with time pressure and cumulative earnings?

- **RQ5 (Order Effects).** Does prior experience with flat fare pricing raise the rejection threshold in negotiated mode?

For the full experiment specification — including literature review, analysis plan, statistical power calculations, and survey instruments — see [`docs/experiment-design.md`](docs/experiment-design.md).

## Technology

| Component | Implementation |
|-----------|---------------|
| Map | Leaflet.js with CARTO Voyager raster tiles |
| Routing | Open Source Routing Machine (OSRM) public demo server |
| Demand overlay | Procedural hexagonal grid with time-varying demand |
| Audio | Web Audio API (procedural, no external files) |
| Haptics | `navigator.vibrate()` on offer arrival |
| Share | html2canvas screenshot + Web Share API |
| Data storage | `localStorage` (game version) |

The game is a single HTML file with no build dependencies beyond the CARTO API key injection. It loads Leaflet and html2canvas from public content-delivery networks (unpkg and jsDelivr).

## Citation

If you use this software in research, please cite it as:

```bibtex
@software{pattanaik2026citydriver,
  title = {City Driver: A Browser-Based Research Instrument for Studying Fare Framing Effects on Gig-Driver Trip Choices},
  author = {Vishwajeet Pattanaik},
  year = {2026},
  url = {https://github.com/vpattanaik/city-driver}
}
```

## License

[MIT License](LICENSE)

## Acknowledgements

Map tiles by [CARTO](https://carto.com/) using [OpenStreetMap](https://www.openstreetmap.org/) data. Road routing by the [Open Source Routing Machine (OSRM)](http://project-osrm.org/) public demo server.
