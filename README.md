# Traffic Guardian AI

Machine-learning traffic decision-support prototype for Bengaluru. It predicts
road congestion, estimates incident clearance time, scores corridor health with
a transparent Traffic Health Score (THS), and plans routes — all served by a
FastAPI backend with a built-in browser interface.

![Congestion prediction](docs/images/predict.png)

## Features

- **Congestion classification** — Random Forest classifier (Low / Moderate / High / Severe) with confidence, class probabilities and SHAP-based explanations of the top contributing features.
- **Clearance-time estimation** — Random Forest regressor plus a physics-based queue model (HCM residual capacity) for incident clearance and queue build-up.
- **Traffic Health Score** — an explicit, formula-based 0–100 score (not a black box).
- **Route planner** — road-graph routing across Bengaluru landmarks with per-segment congestion; uses OSRM, Open-Meteo and (optionally) TomTom when reachable, otherwise a labelled fallback estimate.
- **City corridors & priority dispatch** — corridor status dashboard and a simulated green-wave calculation for emergency vehicles.
- **REST API** with interactive docs at `/docs`.

| Route planner | City corridors | Priority dispatch |
|---|---|---|
| ![Route](docs/images/route.png) | ![Corridors](docs/images/corridors.png) | ![Dispatch](docs/images/dispatch.png) |

## Quick start

Requires Python 3.11+.

```bash
git clone https://github.com/dhanikgk/Traffic-guardian-ai.git
cd traffic-guardian-ai
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
./run.sh                           # Windows: run.bat
```

Open <http://127.0.0.1:8000> for the web app and <http://127.0.0.1:8000/docs> for the API docs.
The trained models are already included in `outputs/models/`, so no training is needed to run.

Or with Docker:

```bash
docker compose up --build
```

### Optional configuration

Copy `.env.example` to `.env` to add a free [TomTom](https://developer.tomtom.com) key for live congestion. Everything works without it.

## API overview

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | Service and model status |
| POST | `/api/predict` | Congestion class, confidence, THS, SHAP reasons, clearance estimate |
| GET | `/api/landmarks` | Bengaluru landmarks used by the route planner |

More endpoints (routes, corridors, priority dispatch) are listed in `/docs`.
A ready-made [Postman collection](docs/Traffic_Guardian_AI.postman_collection.json) is included.

Example:

```bash
curl -X POST http://127.0.0.1:8000/api/predict \
  -H "Content-Type: application/json" \
  -d '{"car_count": 85, "bike_count": 65, "average_speed": 11, "hour": 18, "incident_exists": true, "severity": 4, "blocked_lanes": 2}'
```

## Retraining the models (optional)

```bash
python -m app.services.training_service
```

This regenerates the feature store (`data/processed/`, git-ignored), retrains both models and rewrites the files in `outputs/`.

## Project structure

```
app/
├── routers/        # FastAPI endpoints (health, prediction, route, operations)
├── services/       # prediction, routing, THS, clearance physics, training pipeline
├── repositories/   # model loading and Bengaluru road graph
├── models/         # feature engineering and model training
├── schemas/        # Pydantic request/response models
├── database/       # data loading and synthetic data generation
├── config/         # settings and feature dictionary
├── middleware/     # CORS and request logging
├── exceptions/     # custom errors and handlers
└── utils/          # shared traffic formulas, logger
static/             # single-page web interface
data/               # raw inputs and real METR-LA sensor topology
outputs/            # trained models and evaluation reports
tests/              # API smoke tests
docs/               # Postman collection and screenshots
```

## Tests

```bash
pip install -r requirements-dev.txt
pytest
```

## About the data and limitations

- The road topology used for training comes from the real METR-LA sensor network (207 sensors, real coordinates and distances).
- Traffic readings, weather, holidays and incidents used to train the models are **simulated** (see `app/config/feature_dictionary.yaml`). Reported metrics describe performance on this prepared data and do not prove real-world accuracy in Bengaluru.
- The City Corridors view uses a predefined sample data set and is not a live sensor feed.
- Priority Dispatch is a simulated calculation; it does not control real traffic signals.
- Clearance and congestion outputs are estimates and must not replace emergency-service judgment.

## Tech stack

Python · FastAPI · Uvicorn · scikit-learn · SHAP · pandas · NumPy · Pydantic · Leaflet · Chart.js
