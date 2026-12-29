# AMRAP and Supersets — Design Brief

Audience: design agent. This describes **what** the app shows when exercises are grouped into an AMRAP or a superset — picking them, building the workout, and doing it in a session — and **why**. Visual language is the designer's call, within the existing FitTap design system (cards, pill buttons, chips, chip bottom sheets, rating strip).

---

## 1. Context

FitTap is a minimal-tap fitness logger. Logging must work one-handed, mid-set, with sweaty hands. Screens stay calm; density is a bug.

Today a workout is a list of exercise cards, each with sets of reps × weight, done one after another. Two common ways of training do not fit that:

- **AMRAP** ("as many rounds as possible"): for a fixed time, repeat a short list of moves and count the rounds.
- **Superset**: two or three exercises done back to back as one round, for a number of sets.

The owner's real workout, used as the AMRAP example below:

1. Clean & jerk — 4 × 6 (normal exercise card)
2. **AMRAP, 20 min — 5 pull-ups, 10 push-ups, 15 squats**
3. Abs — 4 sets (normal exercise card)

Superset example: **bench press 8 × 60 kg + bent-over row 8 × 50 kg, 3 sets**.

## 2. The two groups

Both start the same way — pick several exercises together — and differ after that.

| | AMRAP | Superset |
|---|---|---|
| What it is | One block with one score | Normal exercises tied together |
| Set when building | Minutes, and reps per move (a move may have a weight) | Sets, reps and weight per exercise, as today |
| In the session | A countdown and one tap per round | Sets alternate: A1, B1, A2, B2… |
| Result | Rounds completed — no partial rounds | Each exercise keeps its own logged sets |

## 3. Deliver these screens

### A. Picking — the Add Exercise screen

The screen today: a toolbar with back and the title; a floating bar with a round `+` (create exercise) and a scrolling row of filter chips (All, Cardio, Chest, Back…); a multi-select exercise list; a bottom green button ("Add 3 Exercises · 1 set each").

Add two **mode pills** at the start of the chip row: **AMRAP** and **Superset**.

- They are modes, not filters, and must look it (an icon, an accent when on). Only one can be on; tapping it again turns it off.
- The filter chips keep working while a mode is on — pull-ups come from Back, push-ups from Chest — and picks survive switching filters.
- With a mode on, picked rows show their **order number** (1, 2, 3 in the order tapped), because order is the round.
- Cardio exercises cannot be picked while a mode is on; show them as unavailable.
- The green button names what it will make: **"Create AMRAP · 3"** / **"Create Superset · 2"**. A superset needs at least two picks; an AMRAP needs one.

Design these states: no mode (as today), AMRAP on with nothing picked, AMRAP on with three picked, Superset on with two picked.

### B. Building the workout (edit mode)

**AMRAP card.** It arrives filled in, so the user only corrects what is wrong.
- Header: "AMRAP" and a **time pill** ("20 min", the default). Tapping it opens the existing chip bottom sheet with minutes: 10 / 12 / 15 / 20 / 30.
- One row per move: name on the left, a **reps pill** on the right (opens the existing reps sheet). A weighted move also shows a weight pill.
- Last row: `+ Add move`, which opens Add Exercise with the AMRAP mode already on.
- Removing or reordering a move, and removing or reordering the whole card, follow the existing exercise card behaviour.

**Superset.** The exercises stay normal exercise cards with their set rows and reps / weight pills, visibly **tied together** as one unit with a "Superset" label. How they are tied is the designer's call.
- The set count is shared: adding or removing a set applies to every exercise in the superset.
- The unit moves and deletes as one. It can be ungrouped back into separate exercises, and one exercise can be taken out of it.

**Read mode** (the workout's details, not editing), compact for both:
- "AMRAP · 20 min" / "5 pull-ups · 10 push-ups · 15 squats" / "Last: 8 rounds" when there is history.
- The superset's exercises shown tied together, with their sets summarised as today.

Both must read as a different kind of thing from a single exercise card at a glance, without being louder than their neighbours.

### C. Doing the workout (session)

**AMRAP card — design each state:**

1. **Ready.** The recipe, the time, "Last: 8 rounds", and a large **Start** button. A quiet secondary option, "Log without timer", for users who ran their own clock.
2. **Running.** This is the state that matters most.
   - A big countdown.
   - The round count so far.
   - One very large **+1 round** button — the only thing tapped during the 20 minutes, with tired hands and no attention to spare. It needs clear confirmation of each tap.
   - A small undo for a mistaken tap.
   - The recipe stays visible, small, so the user can check what a round is.
   - Quiet pause and "End early" controls that cannot be hit by accident.
3. **Time's up.** The card shows the result, "8 rounds", with a simple way to correct it by one or two, and a confirm. The app gives a haptic and a sound at one minute left and at the end; show how the card marks the last minute.
4. **Logged without timer.** A chip row of round counts centred on last time's score (6 · 7 · **8** · 9 · 10); one tap logs it.
5. **Done.** The card collapses to "AMRAP · 8 rounds", with "+1 vs last time" when it beat the previous score. The existing "How did it feel?" rating strip tucks under the card, exactly as it does for a finished exercise.

**Superset — design:**

1. **In progress.** The tied cards with their set rows. Sets are checked off as today, one tap each; the design must make the **next set** obvious as it alternates between the exercises (A1 → B1 → A2 → B2).
2. **Done.** Each exercise still gets its own "How did it feel?" rating; show how the ratings appear for a tied unit without cluttering it.

## 4. Interaction budget

- Building the AMRAP example: about a dozen taps, once.
- AMRAP in the session: Start, one tap per round, one confirm, one rating. Nothing else is required.
- AMRAP without the timer: two taps (a round chip, a rating).
- A superset costs no more taps in the session than the same exercises done separately.

## 5. Hard exclusions

- No partial rounds or extra-reps entry for an AMRAP.
- No per-round split times, pace, or charts on the session card.
- No EMOM, For Time, circuits, or other group types — only these two modes.
- No cardio moves inside an AMRAP or a superset.
- No keyboard anywhere; values come from chips and pills.
- No new colours or type styles outside the design system.

## 6. Out of scope for this brief

Apple Watch, rest timers, the Statistics view of AMRAP results, and coach suggestions.
