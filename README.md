# domain-fluency-check

An Elixir command-line self-assessment for the argument in
[Domain Fluency: Why Learning the Space Is Not the Same as Being Fluent In It](https://www.onegtmlab.dev/blog/domain-fluency-why-learning-the-space-is-not-the-same-as-being-fluent-in-it).
The post separates vocabulary (retrievable, the entry fee) from fluency (automatic, used correctly under pressure on a live
call). This tool turns its test, its three markers, its three reps and its constraint definition into commands. A person
answers; the code only counts. Elixir 1.14 or newer, no dependencies.

## The pause test and the three markers

Say your buyer's phrase for what you sell, out loud, on a live call, without translating it first. If you paused, you have
vocabulary. If you did not, look for the three markers anyone sitting in on the call can observe:

1. You hear the next objection before it arrives.
2. You use their internal shorthand back to them, correctly.
3. You know which stated requirement is actually negotiable.

```bash
bin/fluency check --paused no --objection yes --shorthand wrong --negotiable no
# No pause, 1 of 3 markers present. Keep taking reps in live conversations.
# Used wrongly: shorthand. Using shorthand slightly wrong is worse than not using it.
```

Answers are `yes`, `no` or `wrong` (used, but not the way an insider would). A pause always reads as vocabulary.

## Constraints, reps and the skill scale

```bash
bin/fluency constraint regulatory   # a regulatory or contractual obligation the buyer cannot waive
bin/fluency constraint technical    # a technical reality that rules out whole categories of solution
bin/fluency constraint metric       # an internal metric the buyer is measured on
bin/fluency constraint preference   # not a constraint: it does not decide whether a deal is possible at all
```

```bash
bin/fluency reps --tickets 12 --calls 3 --constraints 1
# Read the last twenty support tickets: 8 tickets to go
# Sit in on calls silently before you run them: 2 calls to go
# Learn the two or three constraints that shape every deal: 1 constraint(s) to go
```

The post's three reps are reading the last twenty support tickets, listening in on calls before running them (the five
calls here are an example target, not a rule), and learning the two or three constraints that shape every deal.

`bin/fluency matrix 3 2 1 0 1` tallies role scores on the post's scale (3 critical, 2 important, 1 useful, 0 not the job).

## Test

```bash
elixir -r lib/fluency.ex test/fluency_test.exs
```

MIT licensed.
