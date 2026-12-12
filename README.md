# NaijaLabourCards: Plain-Language Explainer Cards for Nigerian Labour Judgments with a Small On-Device Language Model

Favour Adetayo Adeyemi · M.Eng Computer Engineering, CPE869 Natural Language Processing with Deep Learning · Supervisor: Dr Akinlabi

This repository contains the dataset, processing scripts, training and evaluation notebooks, and the mobile application (Hakito) for a study on turning judgments of the National Industrial Court of Nigeria (NICN) into short plain-language "explainer cards" with a fine-tuned small language model that runs offline on a phone. The work is exploratory: the model produces drafts that must be checked by a person, and it is not a source of legal advice.

## Rationale

NICN judgments decide disputes about dismissal, unpaid salary, terminal benefits and workplace injury, but they are long (often 8,000–10,000 words) and written in legal register. Workers who could learn from them rarely read them. A short card that states who went to court, what was asked for, who won, what was awarded and why could make these decisions easier to understand.

Two constraints shaped the design. Many users have budget Android phones and limited or costly data, so the model should run on the phone without a server. The output must also be checkable, so each card carries quotations from the judgment and the app compares every figure on the card with the pasted text.

## Data

### Source and permission

Judgments were taken from the public NICN judgment archive. A request for permission to redistribute the judgments was sent to the court on 2 December 2026 and is pending. Until it is granted, the judgment texts (`data/raw_html/`, `data/text/`, `data/sections/`, `data/train/`) are kept out of this repository; the explainer cards, the split and the judgment index are included.

| Item | Value |
| --- | --- |
| Judgments kept | 134 |
| Court divisions | 29 (Lagos 24, Calabar 12, Abuja 10, Kano 9, Ibadan 8, Yenagoa 8, Jos 7, others) |
| Years | 2013–2026 |
| Excluded | Appellate decisions, criminal matters, duplicates, rulings, judgments that defer to another suit |

### Processing

| Step | Script | Output |
| --- | --- | --- |
| Text extraction, encoding repair, suit number, quality flags | `scripts/extract_text.py` | `data/text/`, `data/judgments.csv` |
| Selection of the opening, reliefs, decision and ending (about 1,500 words) to fit the model's context | `scripts/find_sections.py` | `data/sections/` |
| Card checks: schema, allowed labels, figures and quotations present in the judgment | `scripts/validate_cards.py` | report |
| Prompt/completion pairs and the frozen split | `scripts/build_training_data.py` | `data/train/`, `data/split.json` |
| Library export for the app (reviewed cards only) | `scripts/export_app_cards.py` | `app/assets/cards/` |

### Card schema

| Field | Content |
| --- | --- |
| `suit_number`, `parties` | Case identity |
| `what_they_asked_for` | The reliefs claimed, in plain words |
| `outcome` | `claimant_won`, `claimant_partly_won`, `claimant_lost`, `case_struck_out`, `objection_upheld`, `other` |
| `worker_side` | Which party is the worker: `claimant`, `defendant` or `none` |
| `decision`, `amount_awarded` | What the court ordered; amounts copied exactly as written |
| `reasons` | Exactly three reasons from the court (null where fewer were given) |
| `what_it_means` | One or two sentences for workers |
| `source_quotes` | Word-for-word quotations supporting the decision and the amount |

Labelling rules: *won* means every relief was granted (a smaller sum than asked still counts as granted); *partly won* means at least one relief was refused; *other* covers transfers and consent judgments. The full instructions are in `prompts/card_prompt.md` and the schema in `prompts/card_schema.json`.

Ten cards were written by the author. The remaining 124 were drafted with an AI assistant from the sectioned text and checked by `validate_cards.py`; human review against the judgments is in progress and is recorded in `data/reviewed.txt` and `data/review_log.csv`. Only reviewed cards are shown in the app's library.

### Split

The split is by judgment and frozen in `data/split.json`, so translations of one judgment can never fall in different splits.

| Split | Judgments | Outcomes |
| --- | --- | --- |
| Train | 107 | 60 partly won, 30 lost, 10 won, 4 struck out, 3 other |
| Validation | 14 | 9 partly won, 2 won, 2 lost, 1 struck out |
| Test | 13 | 5 lost, 4 partly won, 3 won, 1 struck out |

## Method

| Setting | Value |
| --- | --- |
| Base model | Gemma 3 270M instruction-tuned (`google/gemma-3-270m-it`) |
| Fine-tuning | LoRA, r = 16, α = 32, dropout 0.05, on q/k/v/o and MLP projections (3.8 M trainable parameters, 1.4%) |
| Optimiser | AdamW, learning rate 1e-4, batch size 1, gradient clipping 1.0 |
| Context | 4,096 tokens; prompt tokens masked from the loss; longest example 3,089 tokens |
| Model selection | Best validation loss (epoch 2 of 4) |
| On-device format | LiteRT-LM `.litertlm`, dynamic int8, prefill block 128 tokens, 287 MB |
| Decoding | Greedy, with JSON-schema constrained decoding (llguidance) on device |

## Reproducing the workflow

The notebooks run on Google Colab (free T4 GPU for training, CPU is enough for export and evaluation). A Hugging Face account that has accepted the Gemma terms is required; enter the access token in the login prompt, never in a notebook.

### 1. Prepare the data

```bash
pip install -r requirements.txt
python scripts/extract_text.py
python scripts/find_sections.py
python scripts/validate_cards.py
python scripts/build_training_data.py
```

`scripts/download_nicn.py` performs bulk download and is to be used only with the court's permission.

### 2. Fine-tune

`notebooks/01_finetune_gemma270m.ipynb`: upload `data/train/*.jsonl`, train, and download the LoRA adapter as a zip.

### 3. Export for the phone

`notebooks/02_export_on_device.ipynb`: merge the adapter and convert the model to `.litertlm` with a prefill block of 128 tokens.

### 4. Evaluate

`notebooks/03_evaluation.ipynb`: scores the base model, the fine-tuned model and the exported file on the 13 test judgments, measures peak memory, and saves every reply to `results/`.

### 5. Run the app

See `app/README.md`.

## Results

All figures are on the 13 held-out test judgments with greedy decoding. With 13 items, a difference of one or two judgments is within noise.

| Stage | Valid JSON | Outcome correct |
| --- | --- | --- |
| Fine-tuned model, PyTorch fp32 | 9/13 | 6/13 |
| `.litertlm`, full precision | 6/13 | 5/13 |
| `.litertlm`, int8 | 3/13 | 0/13 |
| `.litertlm`, int8 + JSON-schema constraint | 8/13 | 4/13 |
| `.litertlm`, int8, prefill 128 + constraint (deployed) | 8/13 | 4/13 |

| Device | Time per judgment | Notes |
| --- | --- | --- |
| Colab CPU (2 vCPU) | about 85 s | 13-judgment average |
| iOS Simulator, Apple silicon | 18–50 s | Warm and cold runs |
| Infinix Hot 60, 8 GB RAM | 214 s and 441 s | Release build, phone charging; the second run was likely slowed by heat |

Peak memory for one judgment fell from 2,798 MB to 2,367 MB when the prefill block was reduced from 1,024 to 128 tokens, with no change in test scores. With the default export, Android's low-memory killer stopped the app on the 8 GB phone.

In both cases examined in detail, the cards had the correct outcome and main award, but the explanation contained errors, including a "what it means" statement that contradicted the ruling. The figure check in the app caught a shrunken amount (N500,000,000 written as N500,000) but cannot catch errors of meaning. Detailed results and interpretation are in [RESULTS_AND_INTERPRETATION.md](RESULTS_AND_INTERPRETATION.md).

## Limitations

* The test set has 13 judgments, so the scores are indicative only.
* Most reference cards were AI-drafted; review is ongoing, and scores will be recomputed on reviewed references.
* The model handles NICN judgments in English only. Pidgin, Yorùbá, Igbo and Hausa cards are planned.
* Explanations are often wrong even when the outcome is right. The cards are drafts, not legal advice.
* On a budget phone a card takes several minutes.

## Repository structure

```
naijalabourcards/
├── README.md
├── RESULTS_AND_INTERPRETATION.md
├── requirements.txt
├── scripts/                 data pipeline
├── notebooks/               fine-tuning, export, evaluation (Colab)
├── prompts/                 card instructions, schema, legal glossary
├── data/
│   ├── cards/en/            explainer cards (JSON, one per judgment)
│   ├── cards/translated/    translations (in progress)
│   ├── judgments.csv        index: id, suit number, judge, division, date, length
│   ├── split.json           frozen train / validation / test split
│   ├── reviewed.txt         cards checked by a person
│   └── review_log.csv       corrections made during review
├── results/                 model replies on the test set
├── paper/                   manuscript
└── app/                     Hakito (Flutter, Android and iOS)
```

## References

1. Gemma Team. *Gemma 3 Technical Report*. arXiv:2503.19786, 2025.
2. E. J. Hu et al. *LoRA: Low-Rank Adaptation of Large Language Models*. arXiv:2106.09685, 2021.
3. Google AI Edge. *LiteRT-LM*. https://github.com/google-ai-edge/LiteRT-LM
4. Guidance AI. *llguidance: constrained decoding for large language models*. https://github.com/guidance-ai/llguidance
5. National Industrial Court of Nigeria. https://nicn.gov.ng
