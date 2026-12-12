# Hakito

Flutter app for reading NaijaLabourCards explainer cards and for generating a draft card from a pasted National Industrial Court of Nigeria judgment with the fine-tuned model running on the device. Android and iOS.

The name blends the Hausa, Igbo and Yorùbá words for "rights" (Haƙƙi, Ikike, Ẹ̀tọ́).

## Features

| Tab | What it does |
| --- | --- |
| Library | Explainer cards that have been checked against the judgment by a person |
| Explain | Paste a judgment and get a draft card from the on-device model, with a check of every figure and quote against the pasted text |
| Settings | Language, model management |

Draft cards are always labelled as unchecked. The figure and quote check cannot detect errors of meaning (who owes whom, or whether a claim was granted), so it is shown as a caution rather than a guarantee.

## Requirements

* Flutter 3.x (stable)
* Android 11 (API 30) or later on a 64-bit (arm64-v8a) device, or iOS 15 or later
* About 1 GB of free storage for the model

## Configuration

Copy `config/env.example.json` to `config/dev.json` (and `config/prod.json` for release builds).

| Key | Meaning |
| --- | --- |
| `FLAVOR` | `dev` or `prod` |
| `MODEL_URL` | Direct download link of the `.litertlm` model. When set, the app downloads the model once inside the app |
| `EXPLAINER_ON_DEVICE` | `true` to enable the on-device explainer. With an empty `MODEL_URL` the model is picked from a file (development only) |
| `EXPLAINER_PREVIEW` | `true` shows a library card instead of running the model (UI testing) |

## Running

```bash
flutter pub get
flutter analyze
flutter test
flutter run --release -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

Use `--release` when measuring speed or memory; debug builds are slower and use more memory.

## Updating the library

The library is generated from the reviewed cards in the repository root:

```bash
python ../scripts/export_app_cards.py --out assets/cards
```

Only card ids listed in `data/reviewed.txt` are exported.

## Code structure

See [ARCHITECTURE.md](ARCHITECTURE.md). Feature folders live in `lib/src/feature/` (library, explain, model, onboarding, settings), each split into `data`, `domain` and `presentation`.
