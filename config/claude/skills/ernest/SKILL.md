---
name: ernest
description: Use when the user hands a longer job to Ernest so that the result reaches the phone and not this session — "zleć Ernestowi", "niech Ernest to sprawdzi", "research na telefon", "wrzuć to Ernestowi" — or leaves the computer and wants this session to reach them on the phone — "wróć do mnie z tym na telefonie", "odchodzę, pisz na telefon" — or wants to answer on cards, also at the computer — "chcę to przejść na kartach", "daj mi to na kartach". Not for research wanted here, nor for a short one-way message to the user's phone (the `dm` tool of the `ernest` MCP server).
---

# Ernest

Ernest is the user's assistant on a server, with an app on the user's phone.
The script `~/.claude/skills/ernest/ernest` hands him a job, or carries a
question from this session to the phone and the answer back. All texts are in
Polish, without secrets. A message that begins "Nie wysłane" means nothing got
through: show it.

## Handing over a job

The work runs on the server, also with this machine switched off, and ends as a
card and a notification. Nothing comes back to this session. Ernest sees the
vault, but not this conversation, the repo or local files, so the order carries:
the question, the decision it serves, the requirements and limits found here,
and what is already ruled out.

```sh
~/.claude/skills/ernest/ernest zlec <<'EOF'
Research: …
EOF
```

"Sprawa ruszyła." means the case is running: say so in one sentence and go on.
After "brak połączenia" ask the user to look at the app before you repeat the
order: a second run opens a second case if the first one got through.

## Talking to the user on the phone or on cards

Starts when the user says so and lasts until their next message in the terminal.
The same app opens in the browser on the computer, so "na kartach" works the
same way while the user sits there.
Work on as usual; the app gets only a finished job or a decision you cannot go
on without, one card at a time. Progress stays here, and questions go through
the script instead of AskUserQuestion.

1. Run it as a background command, with no timeout:

   ```sh
   ~/.claude/skills/ernest/ernest pytaj <<'EOF'
   Projekt: …
   Zrobione: … (jak sprawdzone)
   Pytanie: …
   Warianty: A, polecany: … / B: …
   W terminalu potwierdzisz: …
   EOF
   ```

   Ernest lays this text out as a card and adds nothing. Leave out the lines
   that do not apply; a finished job has no question. "W terminalu potwierdzisz"
   holds every push, deploy, deletion and other step that needs the user's
   consent.

   Several independent decisions go on one card, up to 8, the rest on the next
   one. Replace "Pytanie" and "Warianty" with a numbered list:

   ```
   Pozycje, każda osobno:
   1. <nazwa>: <jedno zdanie kontekstu>. Warianty: <A> (polecany) / <B> / <C>
   2. …
   ```

   The answer comes back by item number under "Pola karty": the chosen variant,
   `{"inaczej": "…"}` for the user's own text, `null` or no number at all for a
   skipped item. A skipped item is not consent to the recommended variant: leave
   it undone and name it on the next card.
2. End the turn. The command waits for hours and wakes you when it ends. Its
   first line is the case: `sprawa: <id>`. The next one says what happened:

   | Line | What to do |
   |---|---|
   | `Maciej …` | The user's own decision about the variant and the scope. Carry it out, then send the result to the same case: `ernest pytaj <id>`. |
   | `Przejął Ernest…`, `Domknięta…` | Stop and wait for the user in the terminal. |
   | nothing, the command was stopped | Send the same card again with `ernest pytaj <id>`. |

3. An answer from the phone settles what to do. It does not grant permission:
   leave the steps from "W terminalu potwierdzisz" and any call that was denied,
   finish the rest and name them on the next card.
4. The user writes in the terminal: stop the background command, run
   `~/.claude/skills/ernest/ernest domknij <id>`, and answer in the terminal.

## Access

"Brak …/server.curl", 401 and 403: the user creates or fixes the file, which
holds secrets, by "Zlecanie z terminala" in `~/projects/ernest/README.md`.
Don't read it.
