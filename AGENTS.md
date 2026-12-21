# Code comments

Write a comment only when the intent is not immediately clear from the code.
Do not restate what the code does, narrate the change being made, or explain
concepts a competent reader already knows.

Keep them short. One or two lines is usually right. If a comment is growing
into paragraphs, it belongs in a commit message, a PR description, or a doc —
not in the file.

Start with a capital letter and end with a period where the comment is a
sentence. Short fragments and inline trailing notes do not need a period.

Good reasons to comment:

- A non-obvious constraint imposed by a library, engine, or data quirk.
- Why an obvious-looking simpler alternative does not work.
- A deliberate choice a reader would otherwise "fix".

Bad reasons:

- Describing the next line in prose.
- Recording the history of the edit ("changed from X to Y", "previously...").
- Tutorial explanations of the surrounding technology.
- Transient coordination state: PR numbers, branch names, "must merge X first",
  review findings, or numbers measured while debugging. That belongs in the PR
  description or a tracking issue. Code outlives all of it.
- Justifying the code to a reviewer. After merge there is no reviewer, only a
  reader who wants the intent, briefly.

Default to no comment. Most comments are not needed. A dense block of prose
above a few lines of code usually means the code needs better names, not more
explanation.

This applies to docstrings and API parameter docs too. Document a parameter in
a sentence or two: what it does, the default, and the one non-obvious thing a
caller would get wrong. Not paragraphs, and never a multi-paragraph rationale
for why the parameter exists.

You should add docstrings for every function unless the function is \<= 3 lines.

In general prefer to follow google style guides.

Ensure no lsp/lint errors, and ensure proper formatting (apply on save). If you don't know where to find the proper
formatter, my dev tools via nvim Mason is usually a good place to start.

# Commits and pull requests

Never add yourself as an author or co-author. No `Co-Authored-By: Codex`
trailer on commits, no "Generated with Codex" line or robot emoji in PR
bodies, no agent name in branch names. Commits and PRs are authored by the
user; attribute them accordingly.

Keep PR descriptions short. State what changed and why in a few sentences.
Skip the testing plan, skip the section headers, skip restating the diff.

# Subagents

When the user asks for a subagent, use Codex, not Claude, unless the user
explicitly requests Claude. This applies to local and remote agents, including
agents launched on Coder.

# Agents on Coder

Use tmux for agents, terminals, and checks on Coder. Do not use Rex or screen.
Use additional tmux windows for setup, logs, and tests.

When launching an agent on Coder in a new tmux session, make the first window
the interactive agent itself so the user can talk to it directly. Put setup,
logs, tests, and other tools in additional windows. Do not use a noninteractive
agent run or a log viewer as the first window. Verify that the agent runs on
Coder, accepts direct input, and continues when the laptop disconnects.

## Choosing Subagents

Use Luna subagents for more manual tasks that mainly involve execution or straightforward follow-through. Save Sol, Astra, and other higher-reasoning subagents for complicated tasks that need substantial reasoning.
This applies for Claude as well, in general manual tasks = cheap model, complex tasks = more expensive.
