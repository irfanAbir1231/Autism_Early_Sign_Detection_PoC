# Sanket · সংকেত

### Early developmental signals, not diagnoses

**A bilingual Android research prototype that helps caregivers observe early development through guided play.** Designed for families of children aged **18–36 months** in Bangladesh, Sanket brings structured activities, on-device sensing and understandable next steps into one short experience.

> **Competition prototype — not a medical device or diagnostic test.** Sanket does not diagnose autism or any other condition, calculate a condition probability, or recommend treatment. Its interpretation rules have not been clinically validated. A result cannot rule out a developmental concern.

[Download the competition APK](https://github.com/irfanAbir1231/Autism_Early_Sign_Detection_PoC/releases/download/v1.2.0/Sanket-1.2.0-competition.apk) · [Release notes](https://github.com/irfanAbir1231/Autism_Early_Sign_Detection_PoC/releases/tag/v1.2.0) · [Measurement specification](mobile/sanket_mobile/MEASUREMENT.md) · [Assistant backend guide](backend/README.md)

## Try the competition demo

1. Download **Sanket-1.2.0-competition.apk** from this repository’s GitHub Release and install it on an Android phone. Android may ask you to allow installation from the browser or file manager you use.
2. Open **Sanket Competition** and choose English or Bangla.
3. Follow onboarding into the demo tour, or select **Full demo tour** from Home.
4. Explore the guided activities, result explanation and session history. The tour uses a **simulated child**, so judges can review the experience without a child, camera or microphone.
5. To observe a real session, leave the demo and follow the caregiver consent, profile and setup flow. Allow sensor permissions when requested.

The competition edition has its own package ID, `com.sanket.sanket_mobile.competition`, and signing key. It installs alongside the original Sanket app and keeps separate app data. Future competition updates must use the same competition signing key.

**Release availability:** guided observation and the simulated demo work offline. The Assistant interface is included, but **this APK has no hosted Assistant endpoint configured**. It shows an availability message instead of requesting a token or generating an answer. Cloud chat requires a separately deployed backend and a new build configured for that endpoint; it is not part of the offline judging demo.

## Why Sanket

Caregivers may notice differences during everyday play but find it difficult to describe what happened. Sanket gives a child consistent opportunities to respond, records derived observations and helps the caregiver prepare a clearer conversation with a professional. It is intended to support observation and communication; it does not replace professional assessment.

A typical session takes approximately **6–8 minutes**, with five or six short activities depending on age. Caregivers can pause or stop. Non-participation is never interpreted as a developmental signal.

## Guided activities

| Activity | Observation focus | Input |
| --- | --- | --- |
| Social Story | Social attention | Calibrated coarse head orientation |
| Name Response | Social orienting | Microphone call onset and head turn, with caregiver fallback |
| Follow My Look | Joint attention | Calibrated head turn and optional toy taps |
| Bubble Trail | Descriptive visual-motor interaction | Touch telemetry |
| Copy Me | Imitation | On-device pose detection |
| Switch It · 24+ months | Descriptive attention shifting | Touch telemetry |

The app supports **English and Bangla**, a guided setup, quality feedback, saved session history and a tour that uses the actual app screens. Camera-based gaze is a coarse head-orientation estimate, not clinical eye tracking.

## Quality before interpretation

Each usable measurement passes calibration and quality checks before interpretation. Poor lighting, missing sensor data, unusable calibration and insufficient participation can exclude a measurement. Baseline hearing, vision or motor concerns suppress affected interpretations. Too little reliable evidence produces **Inconclusive**, rather than reassurance from missing data.

Only four result states are used:

- **No strong follow-up signal observed**
- **Monitor**
- **Discuss with a professional**
- **Inconclusive**

The current engineering rules are `sanket-prototype-rules-v3`. Thresholds and evidence roles are documented prototype choices, not clinically validated cut-offs. See [MEASUREMENT.md](mobile/sanket_mobile/MEASUREMENT.md) for quality gates, construct coverage and interpretation limits.

## Privacy and caregiver control

- Camera and pose processing run on the device. Sanket does not perform facial identity recognition.
- Raw audio and video are not retained. The microphone supplies transient sound-level measurements; derived session records remain on the phone.
- Sensor capture stops when the app is backgrounded. Caregiver consent and permissions are part of the observation flow.
- Cloud chat has a separate consent step. When configured and used, manually typed messages and bounded recent conversation context are sent to the backend and Google Gemini. Profiles, sensor streams, recordings and session history are not automatically attached.
- Chat is ephemeral. API keys, Qdrant credentials and caregiver access tokens are not compiled into this release.

## Assistant architecture

The optional educational Assistant uses the official Google Gen AI and Qdrant Python SDKs. Generation and embedding models are configured separately on the server.

```text
Approved public documents → clean and chunk → Gemini embeddings → Qdrant
Caregiver question → relevant chunks → Gemini answer → validated citations
```

The backend validates citation identifiers against retrieved chunks and returns an insufficient-evidence state when retrieval is inadequate. Qdrant stores public knowledge and source metadata, not child records or personal conversations. Stable chunk IDs, upserts and stale-chunk removal support repeatable ingestion. Local Docker Compose and Qdrant Cloud configuration are covered in the [backend guide](backend/README.md).

A deployment needs HTTPS, authenticated Qdrant, server-side Gemini credentials, an ingested collection and privately provisioned caregiver access tokens. This repository contains the implementation; **a production service is not bundled with the APK**.

## Repository structure

```text
mobile/sanket_mobile/
  lib/core/           Measurement models, quality gates and interpretation
  lib/activities/     Activity analyzers, controllers and views
  lib/runtime/        Calibration and session orchestration
  lib/sensors/        Camera, pose and microphone integration
  lib/presentation/   Caregiver screens and activity presentation
  lib/l10n/           English and Bangla strings
  lib/tour/           Simulated guided demonstration
  test/               Measurement, journey, localization and Assistant tests
backend/
  assistant/          API, ingestion, retrieval and generation
  knowledge/          Approved source manifest and relevance examples
  tests/              Backend safety, retrieval and API tests
```

## Build and verify

The competition build uses **Flutter 3.35.3 / Dart 3.9.2**, Android Gradle Plugin **8.6.1**, Gradle **8.7**, Kotlin **2.1.0**, and a compatible JDK with Java 17 source targets. Install the Android SDK and accept its licenses with `flutter doctor --android-licenses`.

```sh
cd mobile/sanket_mobile
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release --target-platform android-arm,android-arm64,android-x64 --dart-define=SANKET_COMPETITION=true
```

For a signed competition build, create your own private keystore and an ignored `android/competition-key.properties` file:

```properties
storeFile=signing/sanket-competition.jks
storePassword=YOUR_PRIVATE_STORE_PASSWORD
keyPassword=YOUR_PRIVATE_KEY_PASSWORD
keyAlias=sanket-competition
```

Paths resolve relative to `android/`. The build fails if the competition signing configuration is absent. Keep the keystore and passwords private and backed up; a new key cannot update an already installed competition edition. The original application’s signing configuration remains separate in `android/key.properties`.

To enable a deployed Assistant, add `--dart-define=ASSISTANT_BASE_URL=https://YOUR_BACKEND_HOST` to the build. This URL is public configuration. Add `GEMINI_API_KEY` only to the backend’s ignored `.env` file or the hosting provider’s secret store. Never put it in Dart, build flags or APK assets.

Backend setup and checks:

```sh
cd backend
uv sync --locked --group dev
uv run python -m pytest -q --basetemp=data/pytest-check
```

Automated tests use simulated sensors and mocked Google calls. They verify software behavior, not clinical accuracy or the availability of an external hosted service. Real camera performance and usability need further device and caregiver evaluation. No sensitivity, specificity or diagnostic accuracy claim is made.

## Development priorities

The next steps are supervised usability studies, broader device and lighting evaluation, independent review of interpretation rules, and a securely operated Assistant deployment. Clinical validation would require a separate, appropriately designed study before any diagnostic use could be considered.
