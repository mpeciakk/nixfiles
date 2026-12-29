---
name: ernest
description: Use when the user hands a longer job to Ernest so that the result reaches the phone and not this session — "zleć Ernestowi", "niech Ernest to sprawdzi", "research na telefon", "wrzuć to Ernestowi" — or leaves the computer and wants this session to reach them on the phone — "wróć do mnie z tym na telefonie", "odchodzę, pisz na telefon" — or wants to answer on cards, also at the computer — "chcę to przejść na kartach", "daj mi to na kartach" — or closes the laptop and wants this conversation to go on on the desktop — "przenieś to na pc", "zamykam laptopa, dokończ na pc" — or when you are about to give the user three or more steps to do by hand at a device: cables, terminals, a relay, a router, a disk ("podłączam przekaźnik, prowadź mnie") — or asks for a short one-way message on the phone — "daj znać na telefon, jak skończysz", "napisz mi na telefon". Not for steps clicked through in a program, also on a remote computer, nor for research wanted here.
---

# Ernest

Ernest is the user's assistant on a server, with an app on the user's phone.
The script `~/.claude/skills/ernest/ernest` hands him a job, carries a
question from this session to the phone and the answer back, leads the user
through steps at a device, or moves this conversation to `pc`. All texts are in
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

## A short message to the phone

```sh
~/.claude/skills/ernest/ernest powiadom <<'EOF'
Build skończony, testy 54/54.
EOF
```

Ernest lays the text out as a card with a notification. The command returns at
once with `sprawa: <id>`, and no answer comes back to this session: Ernest
handles it himself. The next message on the same matter goes to the same case:
`ernest powiadom <id>`. When you need an answer, use `pytaj` below.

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

## Steps by hand at a device

Starts by itself when you are about to give at least three such steps. The phone
shows one step with its data, and "Zrobione" brings the next one at once,
without you. The card lives beside the terminal until the work ends: the user's
message in the terminal does not end it.

1. Send the whole list, then say in one sentence that the steps are on the phone,
   without repeating them:

   ```sh
   ~/.claude/skills/ernest/ernest kroki <<'EOF'
   {"title": "Stanowisko testowe PLC",
    "steps": [
      {"title": "Wyłącz zasilacz 24 V"},
      {"title": "Podłącz przekaźnik PK-1P",
       "table": {"head": ["Od", "Do"], "rows": [["Y1", "zacisk 1"], ["zacisk 3", "0 V"]]},
       "text": "Zacisków 2 i 10 nie podłączasz."},
      {"title": "Sprawdź przed włączeniem", "text": "Między +24 V a 0 V nie ma zwarcia."}]}
   EOF
   ```

   The outer `title` names the work. A step is what the user does between two
   looks at the phone; switching the power off and checking before switching it on
   are steps of their own. Its `title` says what to do in a few words. `table`,
   with 2 or 3 columns, holds connections and settings; `text` holds what to check
   or avoid. Both are optional, other fields are refused.

   It prints `sprawa: <id>` and the current step. After "Nie wysłane" give the
   steps here.
2. Run `~/.claude/skills/ernest/ernest czekaj <id>` as a background command, with
   no timeout, and end the turn. It ends only when there is something for you:

   | Line | What to do |
   |---|---|
   | `Krok 3 z 6: …`, then `Maciej: …` | Something is wrong at that step. First run `czekaj <id>` again, because until then the app refuses the next message, then answer here. |
   | `Koniec: …` | All steps are done. Check what you can check from here and give the result. |
   | `Domknięta przed końcem. …` | The user stopped the work. Wait for them here. |
   | nothing, the command was stopped | Run `czekaj <id>` again. |

3. The user writes here while the work goes on: run
   `~/.claude/skills/ernest/ernest gdzie <id>` before you answer, to know which step
   they are on. `czekaj` keeps running.
4. The plan changed, or something is missing after the end: send the whole new list
   with `ernest kroki <id>`. Steps already done stay word for word, and a correction
   to one of them goes in as a new step ("Przepnij Y1 z zacisku 1 na 3"). After the
   end also run `czekaj <id>` again.

## Moving this conversation to `pc`

A copy of this conversation goes on in the background on `pc` once somebody
switches it on: in the same directory, on the uncommitted changes. It makes
changes and runs tests; its result and questions go to the phone.

1. Leave the files in a state the copy can start from. Processes do not move:
   stop the ones you started, and close an open card with `domknij`.
2. In the directory the work goes on in, with a timeout of 5 minutes:

   ```sh
   ~/.claude/skills/ernest/ernest przenies <<'EOF'
   <what to finish, what ran here and has to be started again, what the user ruled out>
   EOF
   ```

   After "Przeniesione" say that the laptop can be closed and end the turn without
   touching a file: `pc` may be working already. Any other line: show it, the
   laptop stays open.
3. The user writes here again: before you touch any file, run
   `~/.claude/skills/ernest/ernest cofnij`, with the same timeout.

   | Line | What to do |
   |---|---|
   | `Cofnięte…` | The work is back here. Go on. |
   | anything else | Show it and leave the files alone, until the user says that `pc` is not working on them. |

## Access

"Brak …/server.curl", 401 and 403: the user creates or fixes the file, which
holds secrets, by "Zlecanie z terminala" in `~/projects/ernest/README.md`.
Don't read it.
