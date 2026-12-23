---
name: prototype-ui-in-app
description: Compare user-facing layouts and interactions in the real app and post screenshots to a GitHub issue. For UI decisions only.
disable-model-invocation: true
compatibility: Requires Git, GitHub access, a runnable checkout, and a way to interact with the app and capture screenshots.
---

# Prototype UI in App

## Check the decision first

Read the issue, comments, linked decisions and relevant project instructions. Even when explicitly invoked, apply this workflow only if the reviewer needs to judge what users see or how they interact with the product.

- **Logic only** — If inputs and expected outcomes settle the question, skip the rest of this skill. Answer the underlying request directly with the smallest useful artifact, such as a decision table, worked examples or executable cases. Do not build a viewer, generate UI variants or capture screenshots just to present the logic.
- **UI** — Name the screen or interaction under review and the choice the reviewer needs to make. Continue below.
- **Mixed** — Apply the steps below only to the UI decision. Use representative cases from the rules to exercise the interaction. Keep the full logic matrix separate.

For example, “Which tasks appear for each person?” can be answered by a visibility matrix. “How should we show someone what will become visible before they confirm?” calls for an in-app prototype.

## Prepare the UI comparison

1. Identify the user, the action under review and what must stay familiar.
2. Walk the existing flow. Identify the real route, controls, surrounding content and components to reuse. Preserve the entry point unless changing it is the design question. For example, to explore confirmation after selecting an area, keep the existing Area picker and vary what follows selection.
3. Use a dedicated branch such as `prototype/<issue>-<topic>` from the intended base. Prefer the prototype branch linked in the issue. Keep unrelated changes out. Record the base and branch. Keep the prototype off the main branch and available through implementation.

## Build and exercise

- Build the requested number of options, defaulting to three on the first pass. Vary a consequential interaction, information hierarchy or layout. Use the same scenario and starting data so the differences are easy to judge.
- Run the actual app. Mount new UI in the existing shell and use its navigation, components, styling and responsive behavior. For a new surface, connect it to the place a user would enter it. A standalone HTML recreation cannot establish the fit.
- Isolate experimental code and controls in development. Use realistic fictional data and simulate writes or use a disposable store. Keep each option independently replayable. Provide a simple launch command, direct links or equivalent starting instructions, an easy way to switch and reset, and viewpoint controls when roles matter.
- Walk each option from its real entry point through the result and cancellation or recovery where relevant. Check the target viewport sizes and each affected role. Fix broken interactions and obstructed controls before capture. Capture comparable PNGs of the decision and its effects. Hide review controls when they obscure the design. Inspect every image for legibility and private data.

## Publish for review

Commit and push the runnable prototype. Keep prior rounds reproducible and review screenshots out of Git. Write a self-contained comment for the original issue so reviewers can run the prototype and reproduce each screenshot.

- **Decision** — the question and a short shared scenario.
- **Options** — stable names, embedded screenshots at matching steps, what the user does, the result and the tradeoff. Explain timing, focus or gestures that still images miss.
- **Try it** — linked branch, base revision, immutable commit permalink, setup and launch commands, route or variant selector, reset and a short walkthrough. Identify simulated behavior and review-only controls.
- **Review status** — summarize any feedback, decisions and changes since the previous screenshots. Identify the current options and what remains open. End with one focused question about the consequential difference.

Save the comment as `review.md` beside the sanitized PNGs. Place references such as `![Option A on a phone](./a-phone.png)` beside the corresponding options. From that directory, attach each referenced image to the issue comment. GitHub CLI replaces matching local paths with uploaded URLs.

```sh
gh issue comment "$issue" --repo "$repo" --body-file review.md --attach ./a-phone.png --attach ./b-phone.png --attach ./c-phone.png
```

Verify the pushed revision and check that every image renders in the posted comment. If the command fails, check for a partial post before retrying. Repair the same comment and preserve successful uploads. If blocked, retain the runnable work, images and comment locally and report the missing step. Return the comment and branch links. Leave the issue open for asynchronous review.

## If the user approves a design

Record the chosen option or combination on the issue. Link the exact review comment and note any agreed differences from the screenshots. Return the decision permalink for implementation or `$to-spec`.
