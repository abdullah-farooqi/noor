# AI and automation plan

Written 2026-12-13. Status: proposal, nothing built. Constraint: everything must
be free to run.

## Decisions

- **Most automation needs no model.** Qaza pacing and reminder timing can be
  computed from the prayer log, which already stores when each prayer was logged.
- **The agent runs on the phone.** It costs nothing per use and prayer history
  never leaves the device, which keeps the README's privacy promise.
- **The agent only picks app actions.** It does not write religious content, and
  every change is confirmed by the user before it is saved.

## Rejected

- **Gemini free tier, including through Firebase AI Logic.** The
  [terms](https://ai.google.dev/gemini-api/terms) (effective 2026-03-23) bar apps
  likely to be accessed by under-18s, allow only paid use for users in the EEA,
  Switzerland and the UK, and let human reviewers read free-tier prompts.
- **A religious question-and-answer chatbot.** In
  [IslamicLegalBench](https://arxiv.org/abs/2602.21226) the best of nine models
  was correct 68% of the time and hallucinated 21% of the time. A small on-device
  model is likely to do worse (inference, not measured).
- **Claude Code GitHub Action.** It is billed per API use.

## Facts that shape the order

- `flutter_edge_ai`, the successor to the discontinued `flutter_gemma`, needs
  Flutter 3.44 or later. The app is on 3.32.2.
- A third-party article says bundled models need Android 11 (the app supports
  Android 6) and a 64-bit ARM phone. Not confirmed in official documentation.
- FunctionGemma 270M is about 284 MB
  ([model list](https://fluttergemma.dev/docs/models)). Model licence terms have
  not been read yet.
- Google Play requires in-app reporting for
  [AI-generated content](https://support.google.com/googleplay/android-developer/answer/14094294).

## Step 1: Add free repository automation

Add a Dependabot configuration for pub, Gradle, GitHub Actions and Docker, and a
CodeRabbit configuration. CodeRabbit is
[free on public repositories](https://www.coderabbit.ai/oss); the owner installs
its GitHub app by hand.

- Acceptance: both configuration files are valid; update pull requests are
  grouped and weekly.
- Out of scope: paid services, automatic merging.

## Step 2: Add pace and reminder suggestions from the prayer log

Suggest a daily qaza goal and a better reminder time from the last 14 days of the
user's own log. No model and no network.

- Acceptance: the suggestion is shown with its reason and applied only when the
  user accepts it; unit tests cover an empty log and a full one.
- Out of scope: any model, any network call, silent setting changes.

## Step 3: Add a typed layer of app actions

Define the actions an agent may request: log a prayer, add missed prayers, set
the Jumu'ah time, find an Islamic date, turn a reminder on or off.

- Acceptance: each action validates its input, returns a plain description for
  confirmation and has unit tests.
- Out of scope: any model or chat screen.

## Step 4: Upgrade Flutter to 3.44 or later

Upgrade the SDK and the packages that require it, and pin the same version in the
workflow file and the Dockerfile.

- Acceptance: analysis, all tests including database upgrades, and the Android
  APK succeed.
- Out of scope: new features.

## Step 5: Evaluate on-device function calling

Choose a model by measuring it on a real phone with 50 requests in English and
Roman Urdu. Proposed bar: at least 90% of requests map to the right action, in
under 3 seconds each.

- Acceptance: a written report with accuracy, latency, memory and download size,
  the model licence, and a go or no-go decision.
- Out of scope: shipping any screen.

## Step 6: Add the assistant screen

Only if step 5 says go. An optional model download, a text box, and the actions
from step 3, each confirmed before it runs.

- Acceptance: the app works fully without the download; no request leaves the
  phone; a report button is present.
- Out of scope: religious answers, cloud models, voice input.

## Open questions

- Should users on phones that cannot run the model see the assistant at all?
- Is a phone with Android 11 or later available for step 5?
