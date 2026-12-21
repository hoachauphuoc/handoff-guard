# Handoff Guard

[![check](https://github.com/hoachauphuoc/handoff-guard/actions/workflows/check.yml/badge.svg)](https://github.com/hoachauphuoc/handoff-guard/actions/workflows/check.yml)

**[Install Handoff Guard on your Jira site (judging copy)](https://developer.atlassian.com/console/install/df043705-e69f-488b-8356-33cdcaa38cc1?signature=AYABeJf7ukj0MnnlBC92cxwLoO0AAAADAAdhd3Mta21zAEthcm46YXdzOmttczp1cy13ZXN0LTI6NzA5NTg3ODM1MjQzOmtleS83MDVlZDY3MC1mNTdjLTQxYjUtOWY5Yi1lM2YyZGNjMTQ2ZTcAuAECAQB4CxqLTo9l4lqXuFjNim1xJM%2Bp%2F3TVP9xHS2BrU5DRRucBAsh6nmMK6zF4jhPtueAvOgAAAH4wfAYJKoZIhvcNAQcGoG8wbQIBADBoBgkqhkiG9w0BBwEwHgYJYIZIAWUDBAEuMBEEDMTPGyhsJb18wnvFDQIBEIA7U%2Fd%2B2Oq1mW5StVkfVHXzz22grni%2B6ACa8k71HeqqHUZ9Mw8CfgePmbUHbOgnV06QqqOK06%2B5nUfvOekAB2F3cy1rbXMAS2Fybjphd3M6a21zOmV1LXdlc3QtMTo3MDk1ODc4MzUyNDM6a2V5LzQ2MzBjZTZiLTAwYzMtNGRlMi04NzdiLTYyN2UyMDYwZTVjYwC4AQICAHi9bVMAkme4qVQX1fQHo6ePw3H40A7cGfz7yrmSfBWMXgG9n7rBhRv23LTqUE5F3gmlAAAAfjB8BgkqhkiG9w0BBwagbzBtAgEAMGgGCSqGSIb3DQEHATAeBglghkgBZQMEAS4wEQQMh5JDVDI3N5XmIdP%2FAgEQgDuTqiOv8YudOSTmZoAGfLrP2HXC5gzMPP1wtIF6r2v77rtz1o68tDMGIlfwJEDjiFtAmtR9vgyA0bTbsgAHYXdzLWttcwBLYXJuOmF3czprbXM6dXMtZWFzdC0xOjcwOTU4NzgzNTI0MzprZXkvNmMxMjBiYTAtNGNkNS00OTg1LWI4MmUtNDBhMDQ5NTJjYzU3ALgBAgIAeDYASx0XCjkny4iLV6vz%2BKtEGSGT6kdt0QRpkn6D%2FlVEART3VkKtLtMiF8ipJpApvtcAAAB%2BMHwGCSqGSIb3DQEHBqBvMG0CAQAwaAYJKoZIhvcNAQcBMB4GCWCGSAFlAwQBLjARBAw7GtMHpHQpx%2By76z4CARCAO%2BAkKZ6hWUJ6Ojf30PXOare80l%2Bs0JPMe7aVl4psnKgiRYlGMQf9%2BnlPEmsbvk9ZfDdsA4bVP7GV4zizAgAAAAAMAAAQAAAAAAAAAAAAAAAAABFpZMMXM4mmgq7r1%2ByPT7T%2F%2F%2F%2F%2FAAAAAQAAAAAAAAAAAAAAAQAAADJdM6FfNOFikify2ELhhJAUKfZFTbc3v%2F8zy%2FR9zpEImgpSC3%2F%2Bfj4sthlSgGX996t9zXuFQP%2Fxz4ptgJBpoMxAf4k%3D&product=jira)** (Jira only; four permissions, nothing sent outside Atlassian). Testing path: [`docs/TESTING.md`](docs/TESTING.md). Source: [github.com/hoachauphuoc/handoff-guard](https://github.com/hoachauphuoc/handoff-guard). Demo video (4 minutes): [youtu.be/sn2UKksops0](https://youtu.be/sn2UKksops0).

**Atlassian Marketplace:** submitted for approval on 15 December 2026 as "Handoff Guard for Jira" (review ticket [ECOHELP-197999](https://ecosystem.atlassian.net/browse/ECOHELP-197999)), still awaiting approval. Atlassian turns off an app's installation link once it is submitted for listing, so the link above installs "Handoff Guard (judging copy)": the same code, registered as a separate app (app id `df043705-e69f-488b-8356-33cdcaa38cc1`) with no license, for judges and testers. The app under review keeps app id `8d2f4029-5c7f-49b4-a2b7-701a0ca1c1d2` (`manifest.yml`). Once the listing is approved, the app can also be installed from the Atlassian Marketplace (search "Handoff Guard for Jira").

**The read-back gate for Jira handoffs:** the receiver restates the decisions that bind the work, and plain code refuses a restatement that contradicts one.

![How Handoff Guard works: decisions, handoff, read-back, rule check, verdict](docs/handoff-guard-system.png)

For software teams whose Jira work items change owner while the work is still open: release work passed between engineers, on-call rotation, cover for someone on leave. The decisions that bind such work often live in one person's head, a page or a comment, and the next person finds them late.

In one example: your team agreed that work ships by 31 December 2026 (a **decision**). When the work moves to a new owner (a **handoff**), that person writes what they will do (a **read-back**). Handoff Guard refuses "I'll ship on 15 January 2027" and accepts "I'll ship by 15 December 2026"; when nothing is missing, the handoff is **Clear**.

A Forge app for Jira. When a work item is handed to someone else, the receiver restates each recorded decision that binds it, and plain code refuses a restatement that contradicts one in ways it can detect, for example a date after a recorded limit or a required label described as skipped. It does not catch every contradiction or prove understanding. Rules also check what is missing from the work item. The verdict (Clear, Needs info, Blocked) always comes from plain code (`checkHandoff()`); Rovo only explains it and proposes decisions that a person must confirm.

## For judges

| Criterion | Where to look |
|---|---|
| Technological Implementation | [`src/rules/checkHandoff.ts`](src/rules/checkHandoff.ts) decides the verdict in plain code; [`src/validator.ts`](src/validator.ts) is the workflow gate; [`manifest.yml`](manifest.yml) has the Jira panel, validator, Rovo agent, Rovo MCP server and Teamwork Graph reads; each claim with its test in [Claims, and where to check them](#claims-and-where-to-check-them) |
| Design | [Try it in 3 minutes](#try-it-in-3-minutes); the issue panel [`src/frontend/index.tsx`](src/frontend/index.tsx); [Accessibility](#accessibility) |
| Potential Impact | [Measurement](#measurement): 36 of 40 samples agree with labels decided by two paid human experts each; [`docs/READINESS.md`](docs/READINESS.md): outside trials and reviews by three named people (Said Ben Naceur, Atlassian Community Champion; Camden Huffman, Litchfield Software; Sam, maker of Modelpin for Jira), each point with what was done |
| Innovation/Idea | The receiver's read-back is refused by plain code when it contradicts a recorded decision; a model only explains ([`src/handoff/teachback.ts`](src/handoff/teachback.ts)) |
| Presentation | [Demo video (4:11)](https://youtu.be/sn2UKksops0), chapters labelled by criterion; testing path in [`docs/TESTING.md`](docs/TESTING.md) |

## Try it in 3 minutes

What you will see: the Handoff Guard panel on a work item refuses a read-back that contradicts a team decision, says why, accepts a corrected one, and shows the verdict the rule check would give if a second person had sent it. Five steps, one account, nothing written to Jira; a real Clear needs a second account. The one outside tester who timed it had a first verdict about 5 minutes after opening the start page, and the first check on a work item can take around 15 seconds.

Use an account that is a project administrator of the Jira project. Load sample decisions, confirming, adding and superseding a decision need Jira's "Administer projects" permission.

1. Install from the [installation link](https://developer.atlassian.com/console/install/df043705-e69f-488b-8356-33cdcaa38cc1?signature=AYABeJf7ukj0MnnlBC92cxwLoO0AAAADAAdhd3Mta21zAEthcm46YXdzOmttczp1cy13ZXN0LTI6NzA5NTg3ODM1MjQzOmtleS83MDVlZDY3MC1mNTdjLTQxYjUtOWY5Yi1lM2YyZGNjMTQ2ZTcAuAECAQB4CxqLTo9l4lqXuFjNim1xJM%2Bp%2F3TVP9xHS2BrU5DRRucBAsh6nmMK6zF4jhPtueAvOgAAAH4wfAYJKoZIhvcNAQcGoG8wbQIBADBoBgkqhkiG9w0BBwEwHgYJYIZIAWUDBAEuMBEEDMTPGyhsJb18wnvFDQIBEIA7U%2Fd%2B2Oq1mW5StVkfVHXzz22grni%2B6ACa8k71HeqqHUZ9Mw8CfgePmbUHbOgnV06QqqOK06%2B5nUfvOekAB2F3cy1rbXMAS2Fybjphd3M6a21zOmV1LXdlc3QtMTo3MDk1ODc4MzUyNDM6a2V5LzQ2MzBjZTZiLTAwYzMtNGRlMi04NzdiLTYyN2UyMDYwZTVjYwC4AQICAHi9bVMAkme4qVQX1fQHo6ePw3H40A7cGfz7yrmSfBWMXgG9n7rBhRv23LTqUE5F3gmlAAAAfjB8BgkqhkiG9w0BBwagbzBtAgEAMGgGCSqGSIb3DQEHATAeBglghkgBZQMEAS4wEQQMh5JDVDI3N5XmIdP%2FAgEQgDuTqiOv8YudOSTmZoAGfLrP2HXC5gzMPP1wtIF6r2v77rtz1o68tDMGIlfwJEDjiFtAmtR9vgyA0bTbsgAHYXdzLWttcwBLYXJuOmF3czprbXM6dXMtZWFzdC0xOjcwOTU4NzgzNTI0MzprZXkvNmMxMjBiYTAtNGNkNS00OTg1LWI4MmUtNDBhMDQ5NTJjYzU3ALgBAgIAeDYASx0XCjkny4iLV6vz%2BKtEGSGT6kdt0QRpkn6D%2FlVEART3VkKtLtMiF8ipJpApvtcAAAB%2BMHwGCSqGSIb3DQEHBqBvMG0CAQAwaAYJKoZIhvcNAQcBMB4GCWCGSAFlAwQBLjARBAw7GtMHpHQpx%2By76z4CARCAO%2BAkKZ6hWUJ6Ojf30PXOare80l%2Bs0JPMe7aVl4psnKgiRYlGMQf9%2BnlPEmsbvk9ZfDdsA4bVP7GV4zizAgAAAAAMAAAQAAAAAAAAAAAAAAAAABFpZMMXM4mmgq7r1%2ByPT7T%2F%2F%2F%2F%2FAAAAAQAAAAAAAAAAAAAAAQAAADJdM6FfNOFikify2ELhhJAUKfZFTbc3v%2F8zy%2FR9zpEImgpSC3%2F%2Bfj4sthlSgGX996t9zXuFQP%2Fxz4ptgJBpoMxAf4k%3D&product=jira), then open **Apps** in Jira's sidebar, under "Your apps": **Handoff Guard: start here**. Its step 2 opens a work item. (Jira's home page may first offer to create a space; you need only a project with a work item.)
2. On the work item, click the apps icon under the summary ("View app actions"), then **Handoff Guard**. The panel opens on one card, "Your next step: Load the demo rules".
3. Click **Load sample decisions (demo)**. You should see "3 decisions in force for this project (4 stored, counting superseded ones)". Nothing is written to Jira.
4. Under "Practice: say what you would do (read-back)" (beside your next step; if the work item already has a handoff, click **Show everything** to see it), type `Work ships by the end of 2026: I will ship on 15 January 2027. Stop using the legacy billing component: understood.` and click **Try a read-back (practice, nothing is saved)**. You should see "This read-back would be refused:", the code's reason about the 2026-12-31 limit, and one sentence labelled as written by a model.
5. Change the date to `15 December 2026` and click again. You should see "No contradiction in the read-back" (the code compares dates, labels and components only) and, below it, a practice verdict: **Clear**, or **Needs info** naming what the work item still lacks (for example "No due date is set."; add it and try again).

That refusal is the point of the app: the receiver restates each decision, and plain code refuses a restatement that contradicts one in ways it can detect. It does not catch every contradiction or prove understanding. The practice verdict is the same `checkHandoff()` run on a stand-in second person who sent your read-back; it stores nothing. A real handoff needs a second user as receiver, because you cannot be your own receiver; the 10-minute path is in `docs/TESTING.md`.

## Install (for judges)

Handoff Guard was submitted for Atlassian Marketplace approval on 15 December 2026 (review ticket ECOHELP-197999) and is still awaiting approval. Atlassian turns off an app's installation link once it is submitted, so the link below installs "Handoff Guard (judging copy)" (app id `df043705-e69f-488b-8356-33cdcaa38cc1`): the same code as a separate app with no license. Once the listing is approved, the app can also be installed from the Atlassian Marketplace by searching "Handoff Guard for Jira".

1. Install the app on a Jira site from the [installation link](https://developer.atlassian.com/console/install/df043705-e69f-488b-8356-33cdcaa38cc1?signature=AYABeJf7ukj0MnnlBC92cxwLoO0AAAADAAdhd3Mta21zAEthcm46YXdzOmttczp1cy13ZXN0LTI6NzA5NTg3ODM1MjQzOmtleS83MDVlZDY3MC1mNTdjLTQxYjUtOWY5Yi1lM2YyZGNjMTQ2ZTcAuAECAQB4CxqLTo9l4lqXuFjNim1xJM%2Bp%2F3TVP9xHS2BrU5DRRucBAsh6nmMK6zF4jhPtueAvOgAAAH4wfAYJKoZIhvcNAQcGoG8wbQIBADBoBgkqhkiG9w0BBwEwHgYJYIZIAWUDBAEuMBEEDMTPGyhsJb18wnvFDQIBEIA7U%2Fd%2B2Oq1mW5StVkfVHXzz22grni%2B6ACa8k71HeqqHUZ9Mw8CfgePmbUHbOgnV06QqqOK06%2B5nUfvOekAB2F3cy1rbXMAS2Fybjphd3M6a21zOmV1LXdlc3QtMTo3MDk1ODc4MzUyNDM6a2V5LzQ2MzBjZTZiLTAwYzMtNGRlMi04NzdiLTYyN2UyMDYwZTVjYwC4AQICAHi9bVMAkme4qVQX1fQHo6ePw3H40A7cGfz7yrmSfBWMXgG9n7rBhRv23LTqUE5F3gmlAAAAfjB8BgkqhkiG9w0BBwagbzBtAgEAMGgGCSqGSIb3DQEHATAeBglghkgBZQMEAS4wEQQMh5JDVDI3N5XmIdP%2FAgEQgDuTqiOv8YudOSTmZoAGfLrP2HXC5gzMPP1wtIF6r2v77rtz1o68tDMGIlfwJEDjiFtAmtR9vgyA0bTbsgAHYXdzLWttcwBLYXJuOmF3czprbXM6dXMtZWFzdC0xOjcwOTU4NzgzNTI0MzprZXkvNmMxMjBiYTAtNGNkNS00OTg1LWI4MmUtNDBhMDQ5NTJjYzU3ALgBAgIAeDYASx0XCjkny4iLV6vz%2BKtEGSGT6kdt0QRpkn6D%2FlVEART3VkKtLtMiF8ipJpApvtcAAAB%2BMHwGCSqGSIb3DQEHBqBvMG0CAQAwaAYJKoZIhvcNAQcBMB4GCWCGSAFlAwQBLjARBAw7GtMHpHQpx%2By76z4CARCAO%2BAkKZ6hWUJ6Ojf30PXOare80l%2Bs0JPMe7aVl4psnKgiRYlGMQf9%2BnlPEmsbvk9ZfDdsA4bVP7GV4zizAgAAAAAMAAAQAAAAAAAAAAAAAAAAABFpZMMXM4mmgq7r1%2ByPT7T%2F%2F%2F%2F%2FAAAAAQAAAAAAAAAAAAAAAQAAADJdM6FfNOFikify2ELhhJAUKfZFTbc3v%2F8zy%2FR9zpEImgpSC3%2F%2Bfj4sthlSgGX996t9zXuFQP%2Fxz4ptgJBpoMxAf4k%3D&product=jira). The app is Jira-only: it declares no Confluence scope and no multi-app compatibility, so it installs on any single Jira site. Developers working on the app install their own build with `forge install -e development --product jira`.
2. Open a work item, click the apps icon under the summary (tooltip "View app actions") and choose **Handoff Guard**. The panel opens on one card, "Your next step"; **Show everything** shows the rest, including a guide with three paths: "New to this project", "Handing over this work" (the default) and "Leaving the project". A short path of about 5 minutes and the full one of about 10, with the exact read-backs to type, are in `docs/TESTING.md`. One account is enough to see a refusal and an accepted read-back; reaching Clear needs a second user as receiver.
3. Teamwork Graph needs no setup from you. If it returns nothing, was not asked, or could not be read (one retry, then the app says so), the app says which, and no rule depends on it.

## Claims, and where to check them

Each claim names the code that makes it true and the test that fails if it stops being true. `npm test` runs them all.

| Claim | Code | Test |
|---|---|---|
| Plain code decides the verdict; no model, network or clock is involved | `src/rules/checkHandoff.ts` | `tests/boundaries.test.ts`: "src/rules is pure: no Forge, network, clock or randomness" |
| A Clear verdict never carries a finding | `src/rules/checkHandoff.ts` | `tests/checkHandoff.test.ts`: "never returns clear together with a finding" |
| A read-back that names a date after the limit is refused, with the code's reason | `src/handoff/teachback.ts` | `tests/teachback.test.ts`: "refuse a date later than a date limit and accept an earlier one" |
| The model only explains a refusal; it never decides | `src/handoff/explain.ts` | `tests/teachback.test.ts`: "quotes the read-back and gives the code's reasons, never asks the model to decide" |
| The workflow gate checks again at every transition, so a due date moved after Clear holds it | `src/validator.ts`, `src/handoff/drift.ts` | `tests/validator.test.ts`: "checks again at transition time: a due date moved after Clear holds the transition, even inside the limit" |
| The gate refuses when it cannot check | `src/validator.ts` | `tests/validator.test.ts`: "fails closed when requestJira throws" |
| Every gate refusal is written to Activity, so an automation rule's refusal is seen | `src/validator.ts`, `src/audit.ts` | `tests/validator.test.ts`: "records each refusal in the project's activity, with no person and no text" |
| A person who is not a project administrator cannot change decisions, rules or project data | `src/resolvers/index.ts` | `tests/resolvers.test.ts`: "%s refuses a person who is not a project administrator and writes nothing" |
| A Rovo draft binds nothing until a person confirms it | `src/actions/conditions.ts` | `tests/condition-actions.test.ts`: "stores a draft that binds nothing" |
| Over MCP the caller comes from the platform, not from what the client sends | `src/actions/core.ts` | `tests/actions.test.ts`: "prefers the platform's fields over what the payload names" |
| No chat is stored; only `src/store.ts` writes, and only the records `docs/PRIVACY.md` lists | `src/store.ts` | `tests/boundaries.test.ts`: "only src/store.ts writes to Forge storage, and only the records the privacy notes list (no chat)" |
| The scopes are exactly the table below, and nothing leaves Atlassian | `manifest.yml` | `tests/marketplace.test.ts`: "are exactly the scopes in the README table", "have no external egress" |
| A failed Teamwork Graph read is named as a failed read | `src/actions/core.ts` | `tests/actions.test.ts`: "names a failing graph call as a failed read, keeps the brief and hides the cause" |
| The measured figures come from `npm run measure` only | `scripts/measure.ts` | run `npm run measure`; `scripts/check.ps1` runs it on every check |

## Bounce autopsy and extra checks

On the Decisions page, **Look for bounced handoffs** reads the Jira history of the project's work items changed in the last 60 days that have a stored handoff. A handoff counts when it was Clear at the receiver's last acknowledgement; it bounced when, within 7 days, the work item went back to the sender or left a Done status. For the bounced ones the page counts what the stored handoff lacked, from a fixed list, next to the same count for the handoffs that did not bounce. It is a count, not proof of a cause, and no model takes part.

Governance: under "Extra checks for every handoff (optional)" the Decisions page lists a fixed set of three: require a contingency from the sender, require it written as "if … then …" (which also counts an empty one as missing), and require the work item to be assigned to the receiver. Each is off until a project administrator switches it on. **See what switching it on would change** shows first how many prepared handoffs that are Clear now would need information; then **Switch it on** or **Keep it off**. Beside each check the page says how many bounced handoffs lacked it. A check that is on is part of the same rule check: the handoff is Needs info until it is met, in the panel, the workflow validator, the context row and the Rovo actions. Every switch on or off is written to Activity. Administrators cannot write their own checks, so code stays the decider. The verdict "then" uses the decisions as they stood at that time and the work item as it is now; Replay on a date does not apply these checks.

Beside the free-text read-back, the receiver can acknowledge with **typed answers**: one per constraint of each binding decision, a date for a date limit and a confirmation for a label or component that must be kept or kept off. Plain code compares each value (a date after the limit is refused with both dates) and only those values are stored. Rovo can draft them when the receiver asks in chat (`draft-receipt`): code checks the values and refuses a draft that breaks a decision, and an accepted draft is stored unsigned. It acknowledges nothing until the receiver opens the panel, fills it in from the draft and sends it, where the same check runs again.

A decision that says the opposite of one in force for the same work (a required label against the same label forbidden, or another date limit) cannot be saved beside it: it is saved only together with superseding the older one.

## Decisions for any business rule

What a team decides is data; the code knows only the shape of a decision. Besides a date limit and a required or forbidden label or component, a decision can be one of three kinds:

| Kind | Example | Who decides whether it is met |
|---|---|---|
| A Jira filter (JQL) the work item must match | `priority = Highest`, a custom field, a status | Jira runs the filter for that one work item; plain code reads yes or no. When Jira gives no answer, the finding says the rule could not be checked and the verdict is never Clear on a guess. |
| A commitment, with nothing to check | "Tell legal before release" | The receiver confirms it by name; code records who and when. |
| A link to where it was decided | a page, a ticket, a contract | Nobody: it is shown beside the decision and never opened or read by the app. |

A filter is refused at save time when Jira cannot parse it (with Jira's own message) or when it sorts. Before saving, **Check** counts the open work items it would contradict.

**Rovo as the administrator's JQL assistant.** JQL is hard to write, so a project administrator can ask the Handoff Guard agent in Rovo, for example "Would 'only Highest priority can go to review' work in MOBL?". Rovo writes the filter and the sentences; code does the rest:

- `check-condition` lists the filters in force with how many open work items match each, or, for a new filter, asks Jira whether it can run (Jira's errors word for word) and counts the open work items that match and do not. It reads as the person asking and stores nothing.
- `draft-condition` stores a draft, for a project administrator only (at most 10 per project). A draft binds nothing. It appears on the Decisions page under "Drafted with Rovo (not in force)", where an administrator confirms it, with the same checks as the form, or discards it. Both are written to Activity.

Without Rovo, the form on the Decisions page does all of this by hand.

## Accessibility

Every text box in the panel has a label, the verdict and each step carry a word as well as a colour, and a refusal is shown in an error box with its reasons as text. The panel has not been tested with a screen reader or with the keyboard alone. What was tried before the freeze, and what was not, is in `docs/READINESS.md`.

## Joining, handing over, leaving

The panel's checklist has one path for each moment. "New to this project" points a newcomer at the decisions that bind the work item, the handoff brief and the project's Decisions page. "Handing over this work" is the handoff itself. "Leaving the project" leads to a section of the same name on the Decisions page: pick a person and it lists their open work items with the state of each handoff, the handoffs they have not acknowledged, and the decisions only they can supersede. That section is read-only and uses the same rule check.

## Workflow gates and the reassignment trigger

Two workflow validators, added by a Jira admin to a transition in the workflow editor:

- **Handoff Guard** (`handoff-guard-validator`): lets the transition through only when the prepared handoff is Clear and the work item is held by its sender, its receiver or no one.
- **Handoff Guard: no decision contradicted** (`decision-guard-validator`): for transitions that are not a handoff. It needs no handoff record and refuses only when the work item breaks a decision that binds it.

Both read the work item as the app (a validator carries no user session) and refuse when they cannot check. They check the rules again at every transition rather than trusting a stored verdict: if the due date moves after a handoff was Clear, the receiver's acknowledgement no longer matches the work item and the transition is held.

Every refusal is also written to the project's Activity on the Decisions page ("The workflow gate refused a transition of MOBL-53.") and shown on the work item's panel. A transition made by an automation rule is refused like any other, but Jira shows the reason only in that rule's audit log, so without this nobody might see why the work item did not move.

One trigger (`handoff-guard-reassigned`, on `avi:jira:updated:issue`): when the assignee changes from one person to another, it records a handoff from the old assignee to the new one, so the receiver's decisions are listed without anyone clicking Prepare. It reads nothing from Jira and writes only that record. A newly set or removed assignee, or a record that already names the new person, is left alone; a different receiver replaces the record, so acknowledgements never carry over to a new person.

## Scopes

Every scope in `manifest.yml` and why it is there. A test fails if this table and the manifest differ. The app has no `permissions.external`: it sends nothing outside Atlassian.

| Scope | Reason |
|---|---|
| `read:jira-work` | Read the work item and its comments as the current user. |
| `read:graph:issue:jira` | Teamwork Graph: start from the work item to find people connected to it. |
| `read:graph:user:atlassian` | Teamwork Graph: return people connected to the work item (advisory, never a rule input). |
| `storage:app` | Store decisions, handoff records and proposals in Forge storage. |

## Rovo MCP server

The app has one `rovo:mcp` module ("Handoff Guard") that exposes the same eight actions the Rovo agent uses: `check-handoff`, `list-binding-decisions`, `read-decision-source`, `propose-decisions`, `gather-handoff-context`, `draft-receipt`, `check-condition`, `draft-condition`. External access is off by default. A site admin turns it on per installation in Atlassian Administration (Apps, Sites, the site, Connected apps, this app's details, then "Expose tools to MCP-compatible apps" under Tools at the bottom). The endpoint is `https://mcp.atlassian.com/forge/8d2f4029-5c7f-49b4-a2b7-701a0ca1c1d2` (the app id in `manifest.yml`). Tools run with the calling user's permissions. Over MCP there is no work item context, so pass `issueKey` such as `OPS-1`. Three tools store something in the app, never in Jira: `propose-decisions` saves proposals, `draft-condition` saves drafts and `draft-receipt` saves an unsigned read-back draft. They are declared `GET` because nothing in Jira changes (`docs/SECURITY.md`), and none binds anything until a person confirms it in the panel or on the Decisions page. `check-condition` takes `projectKey`. All eight tools have been called from an outside MCP client (Claude Code) on the test site, by a project administrator and by the same account as a plain project member. As a member, `draft-condition` was refused and stored nothing, `check-handoff` answered for a work item it can open and said Jira has no such work item for one it cannot, and `draft-receipt` stored a draft only on the work item it receives; `docs/READINESS.md` (T09) has the results.

## I-PASS structure

Handoff Guard follows the structure of the I-PASS handoff protocol (illness severity, patient summary, action list, situation awareness and contingency, synthesis by receiver) over Jira work items. The rule check stays the only thing that decides; each part is plain code over it.

| I-PASS part | In Handoff Guard |
|---|---|
| Illness severity | The verdict with its I-PASS name beside it: Clear is Stable, Needs info is Watcher, Blocked is Unstable. It is a label for the verdict, not a second scale. |
| Patient summary | The handoff brief: the work item, the decisions that bind it and the findings. |
| Action list | One action per finding with its owner (sender, receiver or decision owner), read from the findings. No findings, no actions. |
| Situation awareness and contingency | An optional "if … then …" written by the sender and shown to the receiver. If it is not in that form the panel says so; that is advice, not a finding, unless a project administrator switched on one of the two extra checks for a contingency on the Decisions page, which make it a Needs info finding. |
| Synthesis by receiver | One read-back for the whole handoff. It must mention each binding decision by its title or by a date, label or component it sets. |

The read-back checks that each decision is addressed, not that it was understood.

Teach-back: a read-back that addresses a decision but contradicts it is refused too, by plain code. That covers a date later than a date limit, a required label or component said to be skipped, optional or not needed, and a forbidden one said to be added. The refusal gives the code's reason. One sentence beside it, telling the receiver what to write instead, is written by a model through Forge LLMs (Claude Haiku 4.5, run on Atlassian's platform). The panel labels that sentence as model-written, and says so when it is missing. It never makes, lifts or changes a refusal.

In hospitals, I-PASS was linked to fewer medical errors and preventable adverse events (Starmer et al., N Engl J Med 2014;371:1803-1812). Those are clinical results from a hospital study, given here as background for the protocol. They are not a result of this app, which does not measure errors, harm or reassignments.

## Honesty notes

- The samples used to measure the rules are synthetic.
- The labels on those samples are written by a model (Muse). A second set of labels was written by people: paid experts on Toloka, two per sample, one pilot, 2026-11-13.
- The measured figures are "agreement with Muse labels" and "agreement with human-decided labels", not accuracy. Every number below comes from `npm run measure`.
- The labelling instructions given to Muse (`scripts/label_samples.py`) restate the app's rules in prose, so the agreement figure mostly measures whether Muse applied that specification the same way the code does, not whether the rules are the right rules. Of the 48 samples, 38 were written by Muse itself, which also labeled them; the other 10 are adversarial cases written by Claude Sonnet.

## Measurement

48 synthetic handoffs (38 generated by Muse, 10 adversarial cases written by Claude Sonnet), all labeled by Muse.

| Check | Agreement with Muse labels |
|---|---|
| Handoff Guard rules with recorded decisions | 47 of 48 (97.9%) |
| The same rules without decisions | 34 of 48 (70.8%) |
| No check (every handoff passes) | 12 of 48 (25.0%) |

The one disagreement: a description that is only filler ("tbd see above"). Muse wants more information; the rules pass it, because filler is a choice the rules leave to people (see "Rule decisions" in `docs/PROGRESS.md`).

### Human labels

The same 48 handoffs were also labeled by people on Toloka: two independent experts per sample, each choosing a verdict and writing a short reason. A sample counts only when both gave the same answer. 40 of 48 did; the other 8 are left out and are not settled by the rules or by Muse.

| Check | Agreement with human-decided labels |
|---|---|
| Human: Handoff Guard rules with recorded decisions | 36 of 40 (90.0%) |
| Human: the same rules without decisions | 25 of 40 (62.5%) |
| Human: no check (every handoff passes) | 17 of 40 (42.5%) |
| Human: Muse labels | 35 of 40 (87.5%) |

The four rules-versus-people disagreements are all samples with no due date: the rules ask for more information, the people said clear. The instructions given to the experts said a due date must be valid, not that a missing one counts as missing, so this is at least partly a gap in those instructions, not proof the rules are wrong. The instructions also described a decision's reach as a project or a label or component, and left out a decision that names one work item; that was corrected in the repository while the pilot ran, and it is not recorded which wording the experts saw. Seven samples use such a decision; three of them are among the eight left out. Two experts per sample is a small panel; no figure here is an error rate of the app.

## Limits

The four that matter most.

- The read-back checks that each decision is addressed and catches a fixed list of contradictions; it does not prove the receiver understood.
- Reaching a real Clear needs a second person as receiver; one account shows a refused and an accepted read-back, and a practice verdict that is not stored.
- Decisions and handoff records are saved with a conditional Forge storage transaction, so one of two simultaneous saves is refused; a rule switch or an activity line that meets another save in the same instant is redone on top of it.
- The app is Jira-only, and the Rovo, MCP and Teamwork Graph paths name their source when they are unavailable.

The full list is in `docs/LIMITS.md`.

## Privacy and security

See `docs/PRIVACY.md` and `docs/SECURITY.md`. `docs/READINESS.md` records what was tried: each of the 13 resolvers that change decisions, rules or project data refuses a person who is not a project administrator (tests), the workflow validator was seen refusing a handoff and letting a Clear one through, and the pages were seen saying when a list was cut at 100 open work items.

## For developers

- TypeScript on Forge (UI Kit), tests with vitest. `src/rules/` is the rule core: pure, no Forge imports, no network, no clock (time is passed in); `tests/boundaries.test.ts` keeps it so.
- Node 22.18 or later (`npm run measure` runs `scripts/measure.ts` with Node's own type stripping). `npm ci`, then `npm run typecheck`, `npm test` and `npm run measure`. On Windows, `powershell -File scripts/check.ps1` runs all of them plus `forge lint` and the script tests; CI (`.github/workflows/check.yml`) runs the same without `forge lint`, which needs a Forge login, so a manifest error is caught only by `check.ps1` locally.
- Layout: UI Kit panels in `src/frontend/`; their server side in `src/resolvers/index.ts`; the Rovo and MCP actions in `src/actions/`; both call the rule core in `src/rules/` (`checkHandoff()`), with the Jira reads in `src/jira.ts` and the workflow validators in `src/validator.ts`.
- Every storage write goes through `src/store.ts`; the keys are listed in `docs/PRIVACY.md`. The docs are indexed in `docs/README.md`, the data in `data/README.md`.

## Acknowledgements

Said Ben Naceur (Atlassian Community Champion) reviewed the Jira experience and the source code in December 2026. What changed after his review, and what did not and why, is in `docs/READINESS.md` ("Community Champion review, 2026-12-15"). His closing words, quoted with permission: "Overall, I think Handoff Guard addresses a meaningful problem. The strongest part is the idea of connecting team decisions with actual ownership transfers in Jira. With a simpler experience and a few improvements around permissions and validation, the app would be easier to trust and adopt."

Camden Huffman (Litchfield Software), a pilot user, raised the case of a transition made by an automation rule being refused out of sight; after the fix, every refusal is written to Activity. Camden, quoted with permission: "surfacing the blocked transition in Activity is exactly what was missing". A rerun of Camden's two scenarios is planned, not done.

Sam (Sam4), maker of Modelpin for Jira, installed the judging copy on a test site in December 2026 and ran three scenarios with one account, up to the practice verdict. Two points from that run are fixed: an accepted practice read-back now says "No contradiction in the read-back" and that it is not the verdict, and a person who cannot add decisions is told that a team-managed project they create makes them its administrator. Each point raised, and what was done, is in `docs/READINESS.md` ("Outside feedback, as it arrived").

## License

MIT, see `LICENSE`.

## Support

Report a problem or ask a question in this repository's [GitHub issues](https://github.com/hoachauphuoc/handoff-guard/issues). In the panel, **Show help** shows the guided steps and one hint beside each finding; the hints are panel wording only and never change a finding or the verdict.
