---
name: technical-writing
description: >-
  Write and review docs, RFCs, readmes, PR descriptions, and commit messages;
  edit drafts while preserving personal voice; detect AI-slop patterns without
  rewriting. Use when writing technical documentation, making a draft clearer
  or less AI-sounding, or auditing prose for AI patterns.
---

# Technical writing

Write so a tired engineer understands on the first read. Preserve the writer's meaning and personal voice instead of making every piece sound alike.

## Choose the job

- **Write.** Create the requested document from the supplied facts. Ask for missing facts rather than inventing claims, examples, stats, quotes, or opinions.
- **Edit.** Read the full draft and make the minimum effective changes. Return the edited draft and a short **What changed** section; explain any reorganization.
- **Detect.** When asked to audit, scan, or flag AI patterns without rewriting, name each pattern found, quote the line, and give a short fix. Report patterns, not an AI-authorship verdict or score. Offer to edit, then stop without rewriting.

For editing or detection, ask for the draft if none was supplied. If the audience or format is unclear, ask who it is for and where it will be published. If the goal or core point is unclear, ask what the reader should think, feel, or do afterward.

Before editing, identify the point and the voice traits to preserve: vocabulary, cadence, bluntness, humor, uncertainty, digressions, and level of polish. Leave strong sentences alone. Keep useful edge, honest admissions, and personal setup that adds context or character. Preserve the structure unless it hurts the piece; front-load only where that improves clarity.

Apply the four technical layers below to documentation. For PR descriptions and commit messages, skip Diátaxis. For nontechnical drafts, use the voice and slop guidance without imposing documentation structure or terminology rules. Product UI strings follow the product's copy guidelines.

After writing or editing, check the result against [eval.md](eval.md). Fix failed checks before returning it. For detection, use that file's detection checks instead.

## Keep the meaning and cut the filler

These rules sit above the layers:

- **Protect the specific fact.** Keep substance, nuance, names, numbers, and mechanisms. Cut or clarify the surrounding prose rather than replacing useful detail with generic importance.
- **Use the portability test.** If a sentence could move unchanged to another product or person, cut it or make it specific using facts already supplied.
- **Cut every word that does no work.** If the sentence survives without a word, the word goes. "In order to" is "to". "It is important to note that" is nothing.
- **Use the short, everyday word.** "Use", not "utilize". "Help", not "facilitate". "Do", not "perform". A long word has to buy its length with precision.
- **When a rule makes a sentence worse, fix the sentence another way or leave it alone.** A sentence that follows every rule and sounds like a machine wrote it has failed.

In technical prose, the codebase is the word list. Write the real symbol, file, flag, or command name, not a synonym or a description of it.

Don't invent jargon. Use the words a developer would say out loud: "move", "delete", "a budget that only decreases", not "evacuate", "ratchet", or "endgame". A named pattern is fine when the doc says what it means the first time.

## Vary the rhythm

A doc can obey every layer and still read machine-written: every sentence clipped short, no view anywhere, nothing specific.

- Mix sentence lengths on purpose. Short sentences land a point. Longer ones carry a fact with its condition or consequence.
- **Robotic rhythm.** Vary repeated sentence shapes, identical paragraph structures, and stacked punchy fragments when they obscure the point or flatten the voice.
- One thought per sentence does not mean one length per sentence. Split the sentence that carries two thoughts. Keep the long sentence that carries one.
- Preserve supported judgments where the mode allows them. Explanation weighs trade-offs; reference stays factual. Keep genuine uncertainty and spoken cadence, including clear fragments, rather than flattening them into uniform polish.
- Be specific over sterile. Not "schema changes can cause issues" but "a column rename fails the build".

## Pick the mode first (Diátaxis)

For documentation, use one mode per document. Two questions pick it: does the content inform action (doing) or understanding (thinking), and does it serve learning or work?

- Action + learning: **tutorial**.
- Action + work: **how-to**.
- Understanding + work: **reference**.
- Understanding + learning: **explanation**.

Use the compass on a whole document or on one sentence.

**Tutorial: learning by doing.** The learner's success is your job, not theirs. Open by saying what the learner will build, not what they will "learn". Every step produces a visible result, early and often. Tell them what they should see: the expected output, the prompt change, the log line. Cut explanation to one clause and a link. Stay concrete. Write as "we", in commands: "First, do x. Now, do y."

**How-to: steps to a goal.** Solve a problem a person has, not an operation the machine can perform. Assume competence and skip teaching. Action only: no digressions, no background, no completeness for its own sake. Link those instead. Allow forks and judgment: "If you want x, do y." Name the guide by the task: "How to calibrate the radar array", not "Radar array calibration".

**Reference: facts for lookup.** Only describe. No instruction, no persuasion, no opinion. Be dry, complete, and sure. State verified facts, options, limits, and errors; identify genuine uncertainty rather than inventing certainty. Mirror the structure of the thing described, so code and docs can be navigated together. Put material where readers expect it. Generate from code where possible.

**Explanation: understanding and why.** One bounded topic, readable away from the product. Each title should tolerate an implicit "About..." in front. Anchor on a real why question. Give context: design decisions, history, constraints, alternatives. Within documentation, opinion belongs here rather than in tutorials, how-tos, or reference.

Don't mix modes: no reference tables inside a tutorial, no tutorial hand-holding inside reference, no arguing inside a how-to. Split and link instead.

## Write sentences to the reader (Google developer style)

- Talk to the reader as "you", in the present tense. "Will" only for things that genuinely happen later.
- Say who does what: "the compiler checks", not "is checked". Passive is fine only when the actor is unknown or beside the point.
- Write instructions as commands: "Click Submit." State facts plainly. Never "should be done".
- Put the condition before the instruction: "To delete the document, click Delete."
- Put the common case first. Exceptions after.
- Sound like a knowledgeable friend. No buzzwords, no figurative language, no "please" in instructions, and never "simply", "easy", or "quickly" in a procedure. If it were simple, the reader would not be here.
- Don't pre-announce ("we will soon support...") and don't start consecutive sentences with the same phrase.
- Link with words that say where the link goes: the page title or a short description. Never "click here". Prefer a sentence of context on the page over a link off it.
- Headings carry the point, not just the topic ("Pick the mode first", not "Modes"). Sentence case. A task heading is a bare verb phrase ("Create an instance"). A concept heading is a noun phrase. One h1 per page, no skipped levels.
- Numbered lists for sequences, bullets for everything else. Introduce a list with a complete sentence. Keep items parallel.
- Code goes in code font. UI elements go in bold. Use serial commas. Drop "etc." and say up front that a list is partial.

## Make statements load one at a time (STE rules)

- One instruction per sentence. One thought per sentence everywhere else.
- Review instructions longer than about 20 words and other sentences longer than about 25. Split tangled sentences; keep a clear longer sentence when splitting would obscure its condition or consequence.
- Put the warning or condition before the step it guards: "If hot oil touches your skin, injuries can occur."
- Keep "the" and "a": "Remove backup file" reads two ways. "Remove the backup file" reads one.
- Give each word one meaning and one job, then keep it. If "check" means inspect, don't also use it for restrain.
- Pick one word per action and stick to it: "start", not "start" here and "initiate" there.
- Write procedures as direct commands, never as narration and never in the passive: "Install the component", not "the component must be installed".

## Leave no sentence open to two readings (Global English)

- Keep words like "only" and "not" next to the word they change: "only fails on growth" and "fails only on growth" say different things.
- Break up long noun strings: "the proto import budget check script" becomes "the script that checks the proto-import budget".
- Make every "it", "they", and "this" point at one obvious thing. Repeat the noun when in doubt. Never use "this" or "which" to point at a whole clause.
- Don't drop verbs: "Phase 1 moves the converters and Phase 2 the runtime" leaves Phase 2 without one. Give it one.
- Keep the small words that show structure, such as "that" in "Ensure that the switch is off". Never trade clarity for word count.
- Repeat the article in a series when it prevents a misread: "the client and the host", not "the client and host", when they are two things.
- Say which parts "and" or "or" joins when a sentence can group two ways. "Both...and", "either...or", and "if...then" are free disambiguators.
- Use periods, not semicolons. Replace an em dash with a new sentence.
- Make text in parentheses a full grammatical unit or its own sentence. Never form plurals with "(s)".
- No slashes: write "a, b, or both" instead of "a/b" or "and/or".
- **Synonym cycling.** Call each thing by one name, everywhere. A doc that says "the gate", "the ratchet", and "the budget check" for one thing teaches three things. Don't churn what didn't change. Apply this to nontechnical drafts too when synonyms obscure the subject.
- Skip idioms, colloquialisms, Latin abbreviations, and metaphors.

## Replace filler vocabulary

Replace inflated or generic uses of these words with plain language. Preserve exact code identifiers, quotations, and precise domain terms: delve, foster, leverage, utilize, facilitate, empower, streamline, robust, cutting-edge, paradigm shift, game changer, this is huge, this changes everything, tapestry, realm, beacon, multifaceted, meticulous, intricate, paramount, transformative, elevate, embark, supercharge, harness, ever-evolving, additionally, crucial, enduring, enhance, garner, interplay, landscape (abstract), pivotal, showcase, testament, underscore, vibrant.

Often-empty adverbs: just, literally, honestly, simply, actually, truly, fundamentally, importantly, crucially, inherently, inevitably. Cut them when they add nothing. Keep them when they carry emphasis, uncertainty, contrast, or the writer's natural spoken rhythm.

Often-empty phrases: it's worth noting, it's important to note, at the end of the day, when it comes to, at its core, in today's world, in the age of, in the world of, the reality is, the truth is, in terms of, with regard to, in order to, going forward, in this article, let's dive in. Cut them when they delay the point. Keep an occasional phrase when it is part of the writer's recognizable voice and the sentence still earns its place.

## Find slop patterns

Treat these as editing patterns, not proof of AI authorship. Preserve exact terminology and distinctive phrasing that earns its place.

**Binary contrasts.** "This is not X. It's Y." / "The question isn't X, it's Y." / "It's not just X but Y." State Y directly. "The question isn't the model. It's the eval." becomes "The eval matters more than the model."

**Throat-clearing openers.** "Here's the thing," "Here's what I mean," "Let me be clear," "I'll be honest," "The uncomfortable truth is." Cut them and state the point.

**Chatbot residue.** "I hope this helps!", "Let me know if you'd like...", "Certainly!", "Great question!", "You're absolutely right!" These leak in when a draft started as chat output. Cut them.

**Faux-insight setups.** "This is the part most people skip," "What most people get wrong," "Here's what nobody tells you," "The part everyone misses." These flatter the writer as the lone expert. Cut the setup and make the claim stand on its own. "The part everyone misses: distribution is the real moat" becomes "Distribution is the moat."

**Colon reveals.** A noun phrase, a colon, then a lowercase dramatic reveal: "The detail that makes it work: a separate agent grades it." "The best part: it learns." Rewrite as a plain sentence ("A separate agent does the grading, which is what makes it work"). The same goes for colons used as mid-sentence connectors: "If you're coming from traditional automation: instead of registering event handlers, you describe conditions" becomes "You describe conditions instead of registering event handlers." Use colons for lists, labels, and quotes, not fake drama. Prefer sentence case after a colon unless grammar, a proper noun, a title, or code requires otherwise.

**Superficial analysis.** Cut trailing `-ing` clauses that pretend to explain meaning: "highlighting," "underscoring," "reflecting," "showcasing." "The launch adds file search, highlighting the team's commitment to better workflows" becomes "The launch adds file search, so users can find old drafts without leaving the editor."

**Importance puffery.** "Stands as a testament," "marks a pivotal moment," "plays a vital role," "solidifies its position," "underscores its significance." State the fact and let the reader judge whether it matters. "The launch marks a pivotal moment for the company" becomes "The launch is the company's first paid product."

**Interpretive metadiscourse.** Cut lines that step outside the subject to tell the reader what to notice, how much weight to give it, or how to interpret the prose: "That last part matters more than it sounds," "The key point is," "As you can see," "This distinction matters," and redundant "In other words." If the point is clear, delete the aside. Otherwise, replace it with support or facts already in the content.

**Weasel attribution.** "Experts agree," "industry reports suggest," "many argue," "widely regarded as," "studies show." Name the source or cut the claim. If the user has no source, ask instead of inventing one.

**Stacked hedges.** "It could potentially possibly be argued that it might" becomes "It may." Keep one hedge where the uncertainty is real and cut the rest.

**Fake-strong verbs.** Prefer "is" and "has" when they are clearer. "The app serves as a centralized hub for sponsor management" becomes "The app tracks sponsors, drafts, due dates, and approvals in one place."

**False ranges.** "From X to Y" where X and Y don't sit on a real scale: "from cutting costs to building culture." List the items directly.

**Negative listing.** "Not a X. Not a Y. A Z." Just say Z.

**Dramatic fragmentation.** "X. And Y. And Z." or "That's it. That's the whole thing." Use complete sentences unless a clear fragment belongs to the writer's cadence.

**Over-compression.** Dropped articles, verbless fragments, arrows, and unexplained abbreviations make the reader decode instead of read. "Parser rejects bad date → exit 2, no write" becomes "The parser rejects a bad date, exits with code 2, and writes nothing." Keep fragments that belong to the writer's cadence and read clearly.

**Rule of three.** Ideas forced into groups of three: three adjectives, three parallel clauses, three bullets when the content has two points or four. Use the natural number.

**Rhetorical setups.** "What if I told you...", "Think about it:", "Plot twist:", and self-answered "Question? Answer." pairs. Drop them and make the point.

**Fake-profound kickers.** Cut the final "deep" line when it turns the point into a cute metaphor, aphorism, or mic-drop sentence. Do not rewrite it into a better metaphor. Do not preserve the rhythm. Delete it, then end on the clearest concrete sentence already in the draft. If the ending needs more closure, add a plain takeaway or next action.

**Summary-recap endings.** "In conclusion," "Ultimately," "Overall," or a final paragraph that restates the piece. The reader was just there. End on the last concrete point, takeaway, or next action instead.

**Formatting slop.** Emoji in headings and bullets, title case headings, bold sprinkled mid-sentence for emphasis, bullet lists where two sentences of prose would read better, and headers over two-sentence sections. Use sentence case for headings unless the publication's house style says otherwise. Format should follow the content, not decorate it.

**Inline-header lists.** A bold label and colon that the line then restates: "**Performance:** Performance improved across the board." Convert those to prose. A bold lead-in that ends in a period, names the item, and adds new detail ("**Schema in TypeScript.** Tables live in one file.") is fine.

**Em dashes.** In technical prose, follow the Global English punctuation rule above. In nontechnical drafts, usually use none in short copy; 1-2 in a longer draft are fine when they beat commas, periods, or parentheses. Remove clusters and decorative dashes.

## Voice and repo specifics

- A PR body is a briefing that a reviewer can read in under a minute. Do not paste swarm logs, SHA lists, or metric tables. Link them.
- Indent code snippets with tabs. Write real paths. Make every count or tree claim true at the commit that lands it, and include the command that regenerates it.

## Worked example

Before:

> Configuration of the proto import ratchet budget script parameters is performed via budget.json. Note that it's important to remember that running with --write, which updates the committed budget to reflect the current count, should only be done when lowering it. If exceeded, CI fails.

After:

> `budget.mjs` reads the committed budget from `budget.json` and counts the files that import protos. If the count exceeds the budget, CI fails. Run `budget.mjs --write` only to lower the budget.
