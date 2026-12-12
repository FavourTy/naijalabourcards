# Results and Interpretation

All scores use the 13 held-out test judgments and greedy decoding. Three checks are reported: whether the reply contains a card that parses as JSON (*valid JSON*), whether its `outcome` equals the reference card (*outcome*), and whether the money figures in `amount_awarded` equal the reference (*amount*). With 13 items, one judgment is 7.7 percentage points, so small differences are not meaningful.

## 1. Fine-tuning experiments

| Run | Model | Data | Learning rate | Best validation loss | Valid JSON | Outcome | Amount |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Exp 0 | SmolLM2-360M-Instruct | 8 train | 2e-4 | 1.558 | 0/1 | 0/1 | 0/1 |
| Exp 1 | Gemma 3 270M | 107 train | 2e-4 | 1.280 (epoch 2; epoch 4 tested) | 10/13 | 8/13 | 3/13 |
| Exp 2 | Gemma 3 270M | 107 train | 1e-4, best epoch kept | 1.285 (epoch 2) | 9/13 | 6/13 | 5/13 |

Validation loss per epoch:

| Epoch | Exp 1 train | Exp 1 val | Exp 2 train | Exp 2 val |
| --- | --- | --- | --- | --- |
| 1 | 1.490 | 1.303 | 1.581 | 1.350 |
| 2 | 1.049 | 1.280 | 1.160 | 1.285 |
| 3 | 0.808 | 1.332 | 0.975 | 1.295 |
| 4 | 0.600 | 1.448 | 0.817 | 1.334 |

Exp 1 overfitted after epoch 2. The lower learning rate in Exp 2 narrowed the train–validation gap at epoch 4 from 0.85 to 0.52. The two runs reach the same best validation loss and differ on about six test items in both directions, so they are indistinguishable at this test size. The 270M model appears to have plateaued on 107 examples; more or better data, or a larger model, are more promising than further tuning. Exp 2 is the deployed model.

Recurring errors: amounts off by orders of magnitude (N500,000,000 written as N500,000), the wrong number of reasons, garbled or invented reasoning, a "what it means" that does not follow from the ruling, and unfinished JSON on the longest inputs.

## 2. Conversion to the on-device format

| Version | Size | Valid JSON | Outcome | Average time, Colab CPU |
| --- | --- | --- | --- | --- |
| Merged model, PyTorch fp32 | — | 9/13 | 6/13 | — |
| `.litertlm`, no quantization | 1,083 MB | 6/13 | 5/13 | — |
| `.litertlm`, no quantization, single 4,096-token prefill | 1,082 MB | 6/13 | 5/13 | — |
| `.litertlm`, dynamic int8 (default) | 293 MB | 3/13 | 0/13 | 52 s |
| `.litertlm`, weight-only int8 | 287 MB | — | — | first judgment did not finish in 1 h |
| `.litertlm`, dynamic int8 + JSON-schema constraint | 293 MB | 8/13 | 4/13 | 104 s |
| `.litertlm`, dynamic int8, prefill 128 + constraint | 287 MB | 8/13 | 4/13 | 85 s |

Checks that ruled out other causes: identical output on repeated runs (decoding is deterministic); the runtime's prompt matched the training chat template; the merged PyTorch model reproduced the fine-tuned scores; prefill block size did not change the scores.

Interpretation:

1. Conversion alone cost about three valid cards even at full precision. Small numerical differences change single tokens under greedy decoding, and the JSON from a 270M model breaks on a single wrong token.
2. The default int8 quantization was too aggressive for a model of this size. The size–quality trade-off has to be measured on the exported file.
3. Constraining decoding to the card's JSON schema recovered structure (3 → 8 valid, 0 → 4 outcome) without changing the file. It fixes the shape of the answer, not its content.
4. The five remaining failures ran into the 1,600-token output limit. The app adds length limits to each field of the schema.

## 3. Memory and speed on a phone

| Measurement | Default export (prefill 1,024) | Prefill 128 |
| --- | --- | --- |
| Peak RAM, one judgment with constraint, Colab CPU | 2,798 MB | 2,367 MB |
| Time for that judgment | 61 s | 54 s |
| Infinix Hot 60 (8 GB), release build | stopped by Android's low-memory killer during prefill | completed |

| Device | Runs | Time |
| --- | --- | --- |
| Infinix Hot 60, Android, release build, charging | 2 | 214 s, 441 s |
| iOS Simulator on Apple silicon | 4 | 18–50 s |

The slower second run on the phone, the opposite of the simulator, is consistent with thermal throttling while charging and memory swapping. Timings on budget phones should be reported as a range over several runs. The remaining peak of about 2.4 GB is not yet explained; candidates are weight unpacking by the CPU runtime and the constrained decoder's tables over Gemma's 262k-token vocabulary.

## 4. Case studies in the app

The same input gave a word-for-word identical card on the simulator and the phone.

**Metu v Genesis Foods Nigeria Ltd (NICN/PHC/62/2023), workplace injury.** Correct: outcome *partly won*; award N11,010,000.00 under the Employee's Compensation Act with 10% interest if unpaid within 60 days; the five reliefs in order. Wrong: the decision sentence repeats itself incoherently; the N500,000,000 claim appears as N500,000; the reasons confuse ages and periods and omit the court's actual reasons (the defendant was the employer, and it failed to report the injury); "what it means" says the worker can recover salary, although the salary claims were refused. The app's figure check flagged the N500,000.

**Ezeani v Fidelity Bank Plc (NICN/LA/606/2019), forced resignation and staff mortgage.** Correct: outcome *partly won*; six months' salary as damages for forced resignation. Wrong: the N21,984,050 that the claimant must repay the bank on its counterclaim is presented as "costs"; the decision says she was entitled to end-of-service benefits, which the court refused; a submission by her counsel is presented as a finding; "what it means" suggests workers can recover benefits and their mortgage loan, the opposite of the ruling. The figure check could not flag these errors because every figure appears in the judgment.

In both cases the headline facts were right and the explanation was wrong. Checks based on figures and quotations catch copying errors but not errors of meaning, so model-made cards are shown as unchecked drafts, and only cards reviewed by a person enter the library.

## 5. Next steps

1. Review the 13 test reference cards and recompute all scores on reviewed references.
2. Score the base model before fine-tuning as a baseline.
3. Rate each field of the model's test cards by hand (correct / partly / wrong) and record whether "what it means" contradicts the ruling.
4. Fine-tune Gemma 3 1B on the same data and compare accuracy, size and phone speed.
5. Repeat phone timings with the device unplugged and cool, and on a lower-end phone.
