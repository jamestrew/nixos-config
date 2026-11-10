# Technical writing checks

Use this after writing or editing. Check applicable items privately as pass or fail; skip checks outside the document's job. Fix failures before returning the result.

For detect requests, use only the detection checks at the end.

## Technical layers

1. Does documentation stay in one Diátaxis mode, with other modes split out and linked? Skip this check for PR descriptions, commit messages, and nontechnical prose.
2. Are instructions direct commands with conditions and warnings before the actions they guard?
3. Do sentences have clear actors, unambiguous pronouns and modifiers, and enough articles and verbs to prevent misreading?
4. Are symbols, paths, flags, and commands exact, and is each concept named consistently?
5. Do headings, links, lists, code formatting, and punctuation follow the technical style rules?
6. Are counts and tree claims current, with a command to regenerate them?

## Editing principles

1. Does the edit preserve the user's point without adding claims, examples, stats, quotes, or opinions?
2. Does it preserve the writer's distinctive vocabulary, cadence, bluntness, humor, uncertainty, digressions, and level of polish?
3. Does it leave strong human sentences alone instead of rewriting them for consistency or making every paragraph equally tidy?
4. Is the amount of cutting proportional to the actual slop, with no aggressive compression that strips out character?
5. Does the draft lead with what the reader needs while keeping personal setup that adds context, tension, or character?
6. Are points front-loaded where that improves clarity without forcing every unit into the same structure?
7. Do sentences earn their place, with concrete facts, protected details, and direct verbs where the draft supports them?
8. Does every generic sentence pass the portability test, or was it cut or made specific to this subject?
9. Is passive voice (be + past participle) rewritten to name the actor, except where the actor is unknown or doesn't matter?
10. Does the edit keep useful edge and preserve structure unless the structure was hurting the piece?
11. Are genuinely tangled sentences fixed while clear spoken cadence, fragments, and changes in pace remain intact?

## Words to cut

1. Are inflated vocabulary, empty phrases, and empty adverbs removed while preserving exact identifiers, quotations, precise domain terms, and meaningful voice?

## Patterns to cut

1. Are binary contrasts, negative listings, rhetorical setups, and throat-clearing openers removed?
2. Are faux-insight setups, colon reveals, superficial analysis, fake-strong verbs, synonym cycling, dramatic fragments, and robotic rhythm fixed?
3. Are importance puffery and weasel attribution replaced with plain facts and named sources, or flagged for the user when no source exists?
4. Is interpretive metadiscourse removed, including authorial metacommentary, reader guidance, emphasis markers, and redundant glossing?
5. Are fake-profound kicker lines deleted instead of rewritten into better metaphors?
6. Are summary-recap endings cut so the piece ends on a concrete point, takeaway, or next action?
7. Is formatting slop removed: Emoji in headings and bullets, title case headings, decorative bold, inline-header lists, bullets that should be prose, headers over tiny sections?
8. Are colons sentence case unless grammar, a proper noun, a title, or code requires otherwise?
9. Are em dashes replaced in technical prose? In nontechnical drafts, are they usually absent from short copy and limited to 1-2 useful instances in longer drafts?
10. Are chatbot residue, connector colons, rule-of-three groupings, false ranges, stacked hedges, and over-compression fixed?

## Final read

1. Does the draft avoid robotic symmetry, repeated sentence shapes, and stacked punchy fragments?
2. Would the writer recognize the edited draft as their own voice?
3. Would the edited draft sound natural if read to a sharp colleague?
4. For edits, does the final output include the full edited draft and a short **What changed** section explaining any reorganization? For new writing, is the requested document returned without an unnecessary change report?

## Detection

1. Does the response name each pattern found with a quoted line and a short fix?
2. Does it avoid rewriting, scoring, or claiming AI authorship?
3. Does it offer to edit without performing the edit?
