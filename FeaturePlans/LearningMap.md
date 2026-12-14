# Learning Map — end-to-end skills on FitTap

A personal map of the skills a senior "architecture to App Store" iOS role expects, against where FitTap stands and how FitTap can teach each one. This is a learning plan, not a scope commitment: [CLAUDE.md](../CLAUDE.md) still wins on what the app builds.

Created 2026-11-28. Backend stack: **Python (FastAPI + Postgres)**, as decided in [AgentSystemPlanning.md](AgentSystemPlanning.md).

## The map

| Skill | Where FitTap stands | How to learn it here |
|---|---|---|
| **Swift / SwiftUI** | Strong: app, Watch app, design system | Keep going |
| **Design & motion** | Strong: design system, animation rules | Keep going |
| **Architecture at scale** | Device only: SwiftData, DI container, Watch sync | Paper design for 1M users: auth, sync API, data model, scaling (stateless FastAPI workers, Postgres replicas, CDN, queues) |
| **Backend (Python + Postgres)** | None | Sync service so workouts are backed up and cross-device: FastAPI, Postgres, migrations (Alembic) |
| **Sign-in** | None | Sign in with Apple, then your own JWTs issued by the FastAPI server, stored in Keychain |
| **Media storage** | None | Progress photos or exercise images: pre-signed upload to S3/R2, served through a CDN |
| **Payments** | None | FitTap Pro subscription: StoreKit 2, verified server-side with the App Store Server API and its notifications |
| **Third-party integrations** | HealthKit and Watch done | Payments and cloud cover the rest |
| **Cloud, monitoring, backups** | None | Deploy the FastAPI service (Fly.io, or AWS/GCP for the bigger picture), logs and metrics, Postgres point-in-time recovery; MetricKit and Xcode Organizer on the app side |
| **CI/CD** | None (GitHub remote exists) | GitHub Actions or Xcode Cloud: build, test, TestFlight. Backend pipeline: test, Docker image, deploy |
| **Testing** | Off by rule (only when asked) | Swift Testing for the app, pytest for the API, when Shota decides |
| **Security** | Not covered | Threat model, rate limiting, secrets handling, ATS, OWASP Mobile Top 10 |
| **App Store release** | Not shipped | Real TestFlight build, then submission |
| **Handover docs** | Strong: `Guides/` system | Keep going |

## Scope decision to make first

FitTap is local-first, and iCloud sync is listed under "later". A backend is not implied by the constitution. Honest reasons to add one:

- Cloud sync and backup across devices.
- Subscription verification on the server.
- A server-side AI coach.

This must be a deliberate decision, recorded in the constitution, before backend work starts.

## Agent-system triggers

A backend, CI and API keys all match triggers in [AgentSystemPlanning.md](AgentSystemPlanning.md). When the backend starts, set up branch and PR flow and CI.

## Suggested order

1. Architecture doc
2. FastAPI service with sign-in
3. Sync
4. StoreKit subscription
5. Cloud deploy and backups
6. CI/CD
7. TestFlight and release
