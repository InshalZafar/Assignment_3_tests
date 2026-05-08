# Aurelia — Selenium Test Suite

Headless-Chrome Selenium suite for the **Aurelia / Tourism Explorer** Flask
application (app repo: [`InshalZafar/Assignment_3`](https://github.com/InshalZafar/Assignment_3)).

> Built for **DevOps for Cloud Computing — Assignment 3 (Spring 2026)**.
> 40 automated test cases on Chrome (headless), runnable locally or as a
> containerized stage in a Jenkins pipeline.

---

## What's covered

The suite exercises the full Aurelia surface — auth, catalogue, search,
profile, wishlist, dashboard, map, and itinerary features.

| # range | Area                                                    |
| ------- | ------------------------------------------------------- |
| 01–15   | Original auth + navigation + page-load smoke tests      |
| 16–25   | Aurelia branding, hero search, categories, dashboard    |
| 26–35   | Star-rating widget, wishlist, profile, plan dates       |
| 36–40   | Theme toggle, footer brand, 404 page, map, search heads |

All cases use **headless Chrome** via Selenium WebDriver, per the
assignment's CI requirement.

---

## Prerequisites

- **Python 3.12+** (3.10 / 3.11 also work)
- **Google Chrome** + **ChromeDriver** on PATH (local runs)
- A live Aurelia instance reachable at `BASE_URL`

For containerized runs (CI), only Docker is needed — Chromium + ChromeDriver
are baked into the image.

---

## Configuration

The suite reads its target URL from an environment variable so the same
code works locally and in CI:

| Variable    | Default                       | Notes                                |
| ----------- | ----------------------------- | ------------------------------------ |
| `BASE_URL`  | `http://127.0.0.1:5000`       | URL of the running Aurelia instance  |

---

## Run locally

```bash
git clone https://github.com/InshalZafar/Assignment_3_tests.git
cd Assignment_3_tests

python3 -m venv venv
source venv/bin/activate           # Windows: venv\Scripts\activate

pip install -r requirements.txt

# In another terminal: start Aurelia (see app repo README) on port 5000
BASE_URL=http://127.0.0.1:5000 pytest -v tests/
```

Generate an HTML report locally:

```bash
pytest -v tests/ \
  --junitxml=results.xml \
  --html=report.html --self-contained-html
open report.html
```

---

## Run in Docker (matches Jenkins)

```bash
docker build -t aurelia-tests .

# Against an app on the host (Linux):
docker run --rm --network host \
  -e BASE_URL=http://127.0.0.1:5000 \
  aurelia-tests

# Against an app container on a shared docker network:
docker run --rm --network aurelia-net \
  -e BASE_URL=http://aurelia-app:5000 \
  -v "$PWD/test-results:/tests" \
  aurelia-tests
```

The container writes:
- `/tests/results.xml` — JUnit XML (consumed by Jenkins)
- `/tests/report.html` — self-contained HTML report

---

## CI integration

This repo is wired into a Jenkins pipeline that lives in the application
repo's `Jenkinsfile`. Pipeline summary:

1. Webhook fires on push to the **app** repo
2. Jenkins builds the app image and brings up `app + db` on a shared docker
   network (`aurelia-net`)
3. Jenkins clones **this** repo, builds the test image
4. Tests run in a container against the deployed app
5. JUnit XML + HTML report are published in Jenkins
6. Result email is sent to the collaborator who triggered the push

See the app repo's `Jenkinsfile` for the full script.

---

## Project layout

```
Assignment_3_tests/
├── conftest.py              # pytest path setup
├── Dockerfile               # python:3.12-slim + Chromium + ChromeDriver
├── requirements.txt         # selenium + pytest + pytest-html
├── .gitignore
├── README.md
└── tests/
    └── test_app.py          # 40 Selenium cases
```

---

## Stable selectors used

To keep the suite resilient to copy/style changes in the app, tests target
a small set of stable hooks intentionally exposed by Aurelia:

- IDs: `#map`, `#dashboard-heading`, `#profile-username`, `#wishlist-heading`,
  `#search-heading`, `#category-heading`, `#plan-title`, `#hero-search`
- Classes: `.brand`, `.dest-card`, `.theme-toggle`, `.luxe-footer`,
  `.cat-pill`, `.star-rating`, `.dest-grid`, `.menu-toggle`
- Data attributes: `[data-weather]`, `[data-count]`, `[data-testid="dest-card"]`
- Form names: `email`, `password`, `username`, `confirm_password`,
  `start_date`, `end_date`, `budget`, `category`, `min_rating`, `q`,
  `destination_id`

---

## License

Coursework / educational use.
