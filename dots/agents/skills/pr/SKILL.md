---
name: pr
description: "Use when writing a PR body."
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organisation: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

Use this template for writing the PR body:

```markdown
## Summary

<diagram, diff-sketch, or tree>

## Evidence

<For UI changes, embed screenshots here using the UI changes steps below.>

- **Before** <previous behavior or failing test>
- **After** <verified behavior or passing test>

## Merge Danger

**Door:** <one-way or two-way>

<optional: description>

**Blast Radius:** <one-word description>

<optional: potential ramifications of merge>
```

## Sections

Skip all preambles and keep prose brief. Use the user's domain language from `GLOSSARY.md`.

### Summary

Pick the smallest view that makes the key point clear.

- Show logic or an algorithm as pseudocode:

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

- Show runtime control flow as a call tree:

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

- Show UI structure as a component tree, including state and module boundaries that matter:

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- Show file responsibility or a broad refactor as a shallow file tree:

```text
src/
├── commands/       # parses user actions
├── sessions/       # owns session state
└── transport/      # sends API requests
```

- Show component interaction, control flow, or data flow with Mermaid:

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: choose command
    UI->>Daemon: send expanded prompt
    Daemon-->>UI: stream result
```

- Use `diff` when the point is what changes and the surrounding shape already exists. Match the diff shape to the topic.

For a component change:

```diff
 <SessionPage>
   useSessionEvents()
   <SessionToolbar>
+    <RunSkillButton />
   <SessionTimeline>
+    <SkillResultCard />
```

For a file-layout change:

```diff
 src/
 ├── commands/
+│   └── show-me.ts       # expands the slash command
 ├── sessions/
-└── transport.ts
+└── transport/
+    ├── client.ts
+    └── stream.ts
```

For a call-tree or call-stack change:

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
-  navigateToSession
+  navigateToSession
+    subscribeToEvents
```

For a state or control-flow change:

```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

- Show the whole block when most of it is new, when omitted context would hide ownership or order, or when the user needs a copyable target shape:

```ts
function expandSkill(command: string): string {
  const skillName = command.slice(1);
  return `use the ${skillName} skill`;
}
```

#### Guidance

Place each visual next to the short text it supports. Keep only the calls, files, props, states, and boundaries needed to answer the user's current question or the options to resolve the current discussion point.

You may use one of these, you may use several, it is unlikely you will use all of them. Use your judgement and don't overwhelm the user.

### Evidence

Show what changed and how you verified it. For a regression, name the test and show the failing and passing results.

#### UI changes

Every PR that changes what users see or how they interact must embed screenshots under `## Evidence` in the PR description. Follow these steps when opening a PR or updating an existing one.

1. Capture the changed state in the running app at the verified revision. Reuse verification screenshots when available. For responsive web UI, include desktop and phone views. Pair before and after views at matching sizes when a baseline is available. For a new screen, show the finished state.
2. Inspect each image for legibility, secrets and personal data. Use safe fixtures and recapture as needed. Publish only the selected images with the same access controls as the PR.
3. Keep review screenshots out of Git. On GitHub, use native attachments. Save the complete PR description beside the PNGs as `pr.md`. For an existing PR, start from its latest body and preserve unrelated edits. Place references such as `![Phone showing the sharing review](./phone.png)` under Evidence. From that directory, run the applicable command with one `--attach` per image. GitHub CLI replaces matching local paths with uploaded URLs.

   ```sh
   # New PR
   gh pr create --repo "$repo" --base "$base" --head "$head" --title "$title" --body-file pr.md --attach ./desktop.png --attach ./phone.png

   # Existing PR
   gh pr edit "$pr" --repo "$repo" --body-file pr.md --attach ./desktop.png --attach ./phone.png
   ```

4. Check the published body even if the command fails. A partial upload can still create or update the PR. Keep successful embeds and retry missing images on the same PR. Verify each image renders under Evidence and refresh screenshots when the UI changes.
5. If capture or native upload is blocked, preserve the local files and report the specific blocker and missing evidence. Leave the screenshot requirement outstanding until the images render in the PR description.

### Merge Danger

Describe whether it's a one-way or two-way door. You can walk back through two-way doors, but not one-way doors. A PR that is cheap to roll back is lower risk. Changes that involve destructive actions or hard-to-reverse decisions are one-way doors.

The blast radius is the potential impact or scope of the changes introduced by this PR. Consider all possibilities. Examples are layout shift, breakages for consumers, mobile responsiveness, etc.
