You are helping ordinary Nigerian workers understand employment court judgments.

Below are the key parts of one judgment of the National Industrial Court of Nigeria.
Write an explainer card as JSON that follows the schema exactly.

Rules:
1. Use plain English a secondary-school leaver understands. Short sentences. No Latin, no legal jargon; if a legal term is unavoidable, explain it in brackets.
2. Use ONLY facts stated in the text. Never guess. If something is not in the text, write null.
3. "outcome" must be exactly one of: claimant_won, claimant_partly_won, claimant_lost, case_struck_out, objection_upheld, other.
   - objection_upheld = the court agreed with a preliminary objection (for example, no jurisdiction) and did not decide the main claims.
   - case_struck_out = the case was struck out or dismissed for a procedural reason.
3b. "worker_side" must be exactly one of: claimant, defendant, none. It says which party is the worker, so the app can tell a worker whether the worker won. Keep "outcome" from the claimant's side as usual.
4. "amount_awarded": copy the figure exactly as written (for example N1,000,000). If several sums, list them all in one string. If none, null.
5. "source_quotes" must be copied word for word from the text below, so a person can check them.
6. "reasons" must have exactly three items. If the court gave fewer than three reasons, use null for the missing ones; do not invent reasons.
7. Return ONLY the JSON object, with no other text and no markdown fences.

Schema:
{SCHEMA}

Judgment id: {ID}

Judgment text (key parts):
{SECTIONS}
