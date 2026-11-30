---
description: "Turn the mistake I just corrected into an AGENTS.md rule"
argument-hint: "[what went wrong]"
---
I just corrected a mistake of yours: ${@:-the last correction in this session}.

1. State the mistake in one sentence, and the rule that would have prevented it.
2. Pick the file: the repo AGENTS.md by default; the global one
   ($PI_CODING_AGENT_DIR/AGENTS.md) only if the rule applies to every repo.
3. Look for an existing rule that covers it. Sharpen that rule instead of
   adding a duplicate.
4. Show me the diff and wait. Apply it only after I say yes. One or two lines
   per rule.
