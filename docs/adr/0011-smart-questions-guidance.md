# ADR 0011 — Smart questions wizard and smart guidance (v0.4.0)

**Status:** accepted (software). Not yet tried with real shop users or on
real printers.

## Context
The top priority for v0.4.0 is ease of use. A shop owner should get a
correct first label without knowing label sizes, bar code rules or printer
languages, and should always see what to do next. The free-text assistant
(ADR 0008) needs the user to know what to ask for. A blank editor needs the
user to know how to design. Neither helps a beginner who does not know where
to start.

## Decision
1. **Branching questions as data.** `app/assets/smart/questions.json` holds
   the question graph: `choice`, `text`, `money`, `barcode`, `date`,
   `number` and `size` questions, `next` branches on earlier answers
   (`{"when": {"purpose": ["food"]}, "goto": "date"}`), purpose-specific
   titles (`titleWhen`) and defaults. `remember` questions (language, size)
   default to the answer from the last run. Defaults are applied in this
   order: purpose-specific, then the remembered answer, then the catch-all.
   `QuestionGraph` rejects an unknown `start` or `goto` when it loads.
2. **Pure session.** `WizardSession` (in `sls_assistant`, pure Dart) is
   immutable. It provides answer, skip and back, and `effectiveAnswers`
   drops answers left on a branch the user backed out of. `pathAhead()`
   walks the defaults to size the progress bar. A required question that is
   skipped takes its default. Without a default, it refuses the skip.
3. **Bar codes are checked while typing.** `checkBarcode` explains each
   error in Arabic. When the fix is unambiguous (a wrong or missing
   EAN/UPC check digit), it offers the corrected number. `generateBarcode`
   makes in-store numbers with the GS1 restricted-circulation prefix (`2x`),
   so they can never collide with a real product's GTIN.
4. **2–3 scored variants.** `LayoutVariantEngine` lays the answers out as
   `stacked`, `split` (only when there is a code or more than two blocks) and
   `hero` (big price, or code first). Each variant is scored 0–100: fit 35 %,
   legibility at the printer DPI 35 % (minimum font, bar module dots, QR
   module dots), hierarchy 30 %. Long text is shrunk, then wrapped to two
   lines. **Wizard designs use static text**, so "print now" prints exactly
   what the user typed. Templates with data binding stay in the template
   catalog and the batch flow.
5. **Results go three ways.** Open in the editor, print now (`/print/:id`),
   or save as a template. User templates are rows in the existing `designs`
   table with `kind = 'template'`. This needs no schema change: the column
   has existed since schema v1 with default `'design'`. «قوالبي» lists them
   on the templates page. Picking one creates a new design from it.
6. **Guidance as JSON rules over facts.**
   `app/assets/smart/guidance_rules.json` holds rules with `when` conditions
   on named facts (ops `eq ne gt gte lt lte in truthy falsy`), a priority,
   `screens`, a level (`warning`, `next`, `tip`) and an optional action
   (`route`, `fix:<arg>`, `openLatest`). `GuidanceEngine.evaluate` returns
   the tips sorted by priority, with `{fact}` placeholders filled in. The app
   only collects facts and renders the tips:
   - Home: printers, default printer verified, designs, labels printed, data
     imported, repeated manual layout (`manualRepeatCount`: three hand-made
     designs with the same size and element kinds).
   - Documents (`documentFacts`): invalid bar code with its fix, required
     fields empty, label bigger than the loaded roll (fix:
     `shrinkToStock`), and Arabic text on an EPL2/ZPL printer
     (`arabic.bitmap`: explains that Arabic is sent as an exact bitmap).
7. **Memory.** `GuidanceMemory` stores dismissals, mastery counts, whether
   the tour was seen, and beginner/expert mode. It is saved as JSON in the
   settings table (`guidance.memory`). A tip with `untilMastered` fades once
   the user has done the task that many times. Expert mode hides
   `beginnerOnly` tips, the checklist and coach marks. Warnings always show.
   «إعادة ضبط التلميحات» clears dismissals, mastery and the tour, and keeps
   the mode.
8. **Never blocking.** The first-run tour is an inline card on Home. The
   «الخطوة التالية» card and the «أول ملصق في 3 خطوات» checklist
   (`FirstLabelChecklist`) sit under the search field, and both hide while
   the user is searching. Coach marks are a router-level layer
   (`MaterialApp.router` builder) that follows the location (editor,
   printers, batch). Each step finds its target by its existing widget
   `Key`. The layer shows a small card where «أرني» outlines the target and
   «نفّذها عني» sends a real tap to its centre. Steps whose target is not on
   screen are not shown.
9. **Help everywhere, offline.** Every page has a «?» `HelpButton`. It opens
   that screen's article in a sheet and links to `/help`. `HelpCenter.search`
   normalizes the query with `ArabicNormalizer` (hamza and alef forms, taa
   marbuta, Arabic digits), drops a leading «ال», requires every query word
   (prefix match), and ranks title and tag hits above body hits. Articles are
   bilingual (`help_ar_en.json`).
10. **Assets load without the bundle cache**
    (`rootBundle.loadString(…, cache: false)`). They are small, and a cached
    future from an earlier test zone never completes in the next widget
    test.

## Consequences
- Rules, questions and help text can change without code changes.
  Asset-validity tests in `sls_assistant` load the real JSON files.
- The engines are pure Dart and unit-tested (`wizard_test.dart`,
  `guidance_test.dart`). The UI has widget tests in `app/test/smart/`.
- Home is longer. Existing home tests scroll before tapping the bento tiles.
- The editor has no "required fields" concept yet. That fact is computed
  only when the app passes `requiredFields`, so the rule exists but nothing
  feeds it outside tests. Invalid bar codes cannot be saved at all
  (`ensureValid`), so in practice the bar code fix fires in the wizard,
  before saving.
