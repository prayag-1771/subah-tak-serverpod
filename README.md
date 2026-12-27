# Subah Tak · सुबह तक

**A bedtime forecast for closed, heated rooms, so the whole family wakes up.** Built on [Serverpod](https://serverpod.dev), in Dart.

**Live on Serverpod Cloud: https://subah-tak.serverpod.space**

**Demo video (2 min 32 s): https://youtu.be/RalBqtYW2pg**

![The live room](docs/room.png)

Every winter in North India, families shut the bedroom and warm it with an LPG heater or a coal angithi. The flame uses up the oxygen and fills the room with a gas nobody can see or smell. In a 15-year study at AIIMS New Delhi, 53 of 56 fatal carbon monoxide cases came in winter ([J Family Med Prim Care, 2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC11368315/)).

An alarm rings when the air is already bad. Subah Tak ("till morning") speaks **at bedtime**, while opening a window is still easy.

## What it does

1. **Forecast.** From the first minutes of the evening the server learns how fast the room fills and how fast it leaks, estimates the oxygen, and names the hour the night could turn dangerous.
2. **Warn.** An old phone by the bed says it in Hindi, with the one thing to do: open the window a little, or take the heater out.
3. **Wake.** If the line is reached, the exhaust fan goes on and the room's alarm rings. If nobody answers in a minute, the family's phone rings. Two minutes later the neighbour's, then everyone's. One tap stops it.

| Page | For |
|---|---|
| `/` | The live room: air, oxygen, forecast, alert, and buttons to change the room |
| `/room/demo` | The phone by the bed |
| `/alert/demo` | The family's phone, and the neighbour's. It rings only if the room does not answer |
| `/plan` | Describe your own room and see its night |
| `/night` | A whole night in about a minute |
| `/call` | The bedtime call for a family with only a basic phone, played in the browser |
| `/ward` | A health worker's list for tonight, from the real weather forecast |
| `/accuracy` | 200 simulated nights, tested in your own browser |
| `/ask` | Questions in Hindi or English, answered only from the safety documents in `subahtak_server/web/knowledge` |

![The room's phone and the son's phone while the alarm rings](docs/phones.png)

## How it uses Serverpod

Everything is one Serverpod server: the room engine, the alert, the database, the API and this website.

- **Models and database.** Rooms, readings, alerts and saved forecasts are Serverpod models, stored in Postgres with Serverpod's own migrations.
- **Row locks.** Each request opens the room in a transaction with its row locked, so ten people pressing buttons at once are taken in turn and every phone sees the same night.
- **No background jobs.** The next step of an alert is stored with the time it is due. The next request brings the story up to the present, so a server that slept in between carries on where it left off.
- **Endpoints and stream.** `room.look`, `room.answer`, `ask.ask` and the stream `room.watch` come with a generated, typed Dart client, ready for a Flutter app.
- **Web server.** The website is built into `web/app` and served by the same server, with a plain JSON API under `/api` that a small box can use too.

```
box or simulated room ──► reading ──► forecast + oxygen ──► bedtime sentence
                                            │
                                            ▼
                  fan + room alarm ─1 min─► family ─2 min─► next door ─3 min─► everyone
                                            └──────── one tap stops it ───────┘
```

Fixed rules make every safety decision and people wrote every sentence. No AI model is used.

## What is real and what is simulated

- **Real:** the forecast, the database, the alert and its timers, the phones that ring while the page is open on them, tonight's weather (Open-Meteo), and the published measurements the numbers are checked against.
- **Simulated:** the demo room (20× speed, 5× while an alarm waits), its people, the families on the health worker's list, and the bedtime call, which has no phone line attached.
- **The box** is an Arduino Mega with MQ-2, MQ-135, PMS7003 and DHT11 sensors, a 16×2 display and a relay for the fan. A box sends its readings to `POST /api/rooms/{id}/reading` with its key.

On 200 simulated nights, 44 turned dangerous and all 44 were warned beforehand, a median of 3 hours 25 minutes ahead. 18 nights had an alarm that was not strictly needed. This is not a certified safety device and does not replace a carbon monoxide alarm.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) (for Dart) and Node 22 or newer.

```bash
dart pub global activate serverpod_cli

# the website, built into the server's folder
cd site/web && npm install && npm run build

# the server, with its own local Postgres
cd ../../subahtak_server
dart pub get
dart bin/main.dart --apply-migrations
```

Open http://localhost:8082. To let a box send readings, set `boxKey` in `config/passwords.yaml`.

## Tests

```bash
cd subahtak_server
dart test test/engine        # the engine against saved reference nights, sentences and answers
dart test test/night         # who is warned, who is woken and when
dart test test/integration   # the rooms through a real server and database

cd ../site && node --test core/test/*.test.ts   # the same engine in TypeScript
```

## Folders

| Folder | What is in it |
|---|---|
| `subahtak_server/lib/src/engine` | Room model, forecast, oxygen, sentences, the health worker's list |
| `subahtak_server/lib/src/night` | The room's story: warnings, the alert, storage with row locks |
| `subahtak_server/lib/src/web` | The JSON API |
| `subahtak_server/web/knowledge` | The safety documents behind `/ask`, in Hindi and English |
| `subahtak_client` | The generated Dart client |
| `site` | The website (React) and the same engine in TypeScript for the pages that run in the browser |

If someone feels unwell in a heated room: open everything, get everyone outside, and call **112** or **108**.
