---
name: to-spec
description: Turn a conversation or approved prototype into a GitHub spec that preserves the agreed design.
disable-model-invocation: true
---

Synthesize the conversation, linked decisions and codebase into a spec without a design interview.

Specs are published as **GitHub issues** via the `gh` CLI.

## Process

1. Explore the repo to understand the current state of the codebase, if you haven't already. Use the project's domain glossary vocabulary throughout the spec, and respect any ADRs in the area you're touching.

2. When the conversation or source issue references a prototype, read the review and decision comments. Inspect the selected variant at the reviewed revision and compare it with the production base. Follow [Approved prototypes](#approved-prototypes) even if the decision came from a different session.

3. Sketch out the seams at which you're going to test the feature. Existing seams should be preferred to new ones. Use the highest seam possible. If new seams are needed, propose them at the highest point you can. The fewer seams across the codebase, the better - the ideal number is one.

Check with the user that these seams match their expectations.

4. Write the spec using the template below, then publish it as a GitHub issue following [Publishing](#publishing) — labelled `ready-for-agent`, no additional triage.

<spec-template>

## Problem Statement

The problem that the user is facing, from the user's perspective.

## Solution

The solution to the problem, from the user's perspective.

## Approved UI and interactions

Include this section only for a prototype-backed feature. Use [Approved prototypes](#approved-prototypes) below.

## User Stories

A LONG, numbered list of user stories. Each user story should be in the format of:

1. As an <actor>, I want a <feature>, so that <benefit>

<user-story-example>
1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
</user-story-example>

This list of user stories should be extremely extensive and cover all aspects of the feature.

## Implementation Decisions

A list of implementation decisions that were made. This can include:

- The modules that will be built/modified
- The interfaces of those modules that will be modified
- Technical clarifications from the developer
- Architectural decisions
- Schema changes
- API contracts
- Specific interactions

Read and follow [Handoff fidelity](IMPLEMENTATION-CONTEXT.md). Preserve the implementation context and rationale here, including relevant paths, code structure, and snippets from the discussion. Include its Codebase context note when applicable. Keep the user-facing stories above; this section carries the technical handoff alongside them.

## Testing Decisions

A list of testing decisions that were made. Include:

- A description of what makes a good test (only test external behavior, not implementation details)
- Which modules will be tested
- Prior art for the tests (i.e. similar types of tests in the codebase)

## Out of Scope

A description of the things that are out of scope for this spec.

## Further Notes

Any further notes about the feature.

</spec-template>

## Approved prototypes

Treat the approved UI and UX as acceptance criteria. A fresh implementer must be able to reproduce the experience without another design pass.

- **Source.** Link the decision comment, named prototype branch, immutable reviewed commit and relevant screenshots. Give the launch command, route, selected variant, starting state and steps to replay it. Verify the revision against the review history. A moving branch tip alone cannot identify the reviewed design.
- **Experience.** Describe the actual layout, content, controls and sequence from entry through outcome. Capture meaningful responsive differences, roles, focus, transitions, cancellation and recovery where demonstrated. Include the steps and results in the issue so the spec survives a missing branch.
- **Exceptions.** Apply explicit user refinements over the captured UI. Identify pieces drawn from other variants, superseded screenshots and review-only controls. For example, retain the existing Area picker and option C’s confirmation, omitting the blue preview banner. If approval or the revision is unclear, identify the gap and keep unapproved choices out of the requirements.
- **Implementation Decisions.** Require production-quality code using the project’s architecture, real data and error handling. Refactor or replace experimental code for reliability and testability. Exclude fixtures, variant switches and demo shortcuts from production. Surface any necessary design deviation for approval.
- **Testing Decisions.** Require a comparison against the approved revision at matching viewports and states, including the recorded exceptions. Pair visual checks with behavioral tests of the agreed interactions and outcomes. Carry the reference and applicable acceptance criteria into any implementation tickets derived from the spec.

## Publishing

Publish the spec as a GitHub issue with the `gh` CLI, labelled `ready-for-agent`. Create that label first if the repo doesn't already have it — `gh` fails the whole create when a label doesn't exist. Pass the body as a file, not inline; spec bodies contain fenced code the shell will mangle.

Title the issue with the feature name, not "Spec: …". Report the issue URL — `/to-tickets` takes the number to break the spec into tickets.
