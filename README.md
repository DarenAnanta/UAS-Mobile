# SugarCane Manager

A Flutter app for managing small-scale sugarcane farms: plantation blocks, harvest records, and weather-based harvest advice — with printable PDF reports.

Built as the final project (UAS) for a Mobile Programming course.

---

## Features

**Cuaca (Weather)**
- Search weather by city using the OpenWeatherMap API
- Harvest recommendation based on current conditions:
  - rain or storm → postpone harvest (water content lowers sugar yield)
  - clear sky or above 30 °C → ready to harvest
  - otherwise → normal, check brix manually before cutting

**Panen (Harvest)**
- Create, edit and delete harvest records: farmer name, weight (tons), quality grade A/B/C, and sugar yield (rendemen)
- Export all records to a PDF report with an estimated value per record

**Kebun (Plantation)**
- Record plantation blocks with variety, planting date and area
- Estimated harvest date shown for each block (planting date + 12 months)

## Tech stack

| | |
|---|---|
| Framework | Flutter (Dart SDK ^3.0) |
| Networking | `http` |
| Backend | MockAPI (REST) for harvest and plantation data |
| Weather | OpenWeatherMap Current Weather API |
| Reports | `pdf`, `printing` |
| Formatting | `intl`, `google_fonts` |

## Project structure

```text
lib/
├── main.dart              # app shell and bottom navigation
├── models/                # harvest, plant and weather models
├── services/              # API clients and PDF generation
└── pages/                 # weather, harvest, plantation and form screens
```

## Getting started

```bash
git clone https://github.com/DarenAnanta/sugarcane-manager.git
cd sugarcane-manager
flutter pub get
flutter run
```

### Configuration

The app needs two external services. Their settings live in `lib/services/`:

| File | Setting |
|---|---|
| `weather_service.dart` | OpenWeatherMap API key |
| `harvest_service.dart` | MockAPI URL for the `laporan` resource |
| `plant_service.dart` | MockAPI URL for the `tanaman` resource |

To use your own backend, create a project on [mockapi.io](https://mockapi.io) with `laporan` and `tanaman` resources, and get a free key from [openweathermap.org](https://openweathermap.org/api).

## Notes

- The MockAPI endpoints have no authentication and are intended for demonstration only.
- The estimated value in the PDF report uses a fixed assumed sugar price; it is not market data.

## Author

**Daren Ananta** — [github.com/DarenAnanta](https://github.com/DarenAnanta)
