# What the judges are asked (Codegeist 2026 rules, read 2026-11-15, read again 2026-12-15)

Source: the official rules at `codegeist2026.devpost.com/rules`, fetched with Tavily. Check the page again before submitting; rules can change.

## Stage One (pass or fail)

The project reasonably fits the theme and reasonably uses the required APIs and SDKs (a Forge app that integrates with at least one of Jira, Confluence, Jira Service Management, Bitbucket, Teamwork Graph, Rovo). Handoff Guard: Forge, Jira, Rovo, Teamwork Graph; category Apps for Software Teams.

## Stage Two (five equally weighted criteria)

| Criterion | What the rules ask | Where we answer it |
|---|---|---|
| Technological Implementation | Does the app feel like a genuine, working, non-trivial implementation when tested, not a shallow wrapper or a single hardcoded demo path? | Pure rule core with tests; read-back teach-back, validator, governance, bounce autopsy; no hardcoded demo path (README "Try it in 3 minutes"); the Rovo, MCP and Teamwork Graph modules |
| Design | A complete, coherent product experience, not a technical proof of concept | One panel and one project page; verdict first; labelled model text; guide checklist; accessibility notes (README) |
| Potential Impact | A credible, specific case for a real problem for a real audience, and does the solution address it based on what is demonstrated? | `docs/DEVPOST.md` problem section with cited studies, `docs/MARKET.md`, the video; outside trials and reviews in `docs/READINESS.md`; a pilot plan in `docs/PILOT.md` (no result yet) |
| Innovation/Idea | How creative and novel is the concept, and does it differ from existing concepts? | The receiver's read-back refused by plain code; the model never decides |
| Presentation | Does the video show the project working end to end? Does the pitch say what problem is solved, for whom and why it matters? Is it easy to follow? | The video (4:11, chapters labelled by criterion in its description); the Devpost "For judges" table; README "Claims, and where to check them" |

Presentation was added to the rules between 2026-11-15 and 2026-12-15; the earlier reading had four criteria. A tie is broken by the criteria in the order listed, Technological Implementation first. The video should be under five minutes (judges need not watch beyond five), public on YouTube.

## What follows for this project

- Potential Impact is judged on what is *demonstrated*. A real pilot is not required by the criterion; a specific, credible case shown on screen is. The video should show the cost and the benefit in the demo site's own history, say it was made for the demo, and not claim results.
- Technological Implementation rewards a working path beyond the demo: say in the text which paths were exercised on the live site and which were not (`docs/PROGRESS.md`).
- Entrants must provide an installation link and a video that "explains the features and functionality through a comprehensive demonstration"; both are still owner tasks in `docs/DEVPOST.md`.
- Bonus prizes named in the rules: Best Agents (Rovo), Best app with Atlassian MCP, Best apps with Teamwork Graph integration, Best Marketplace published app (open to an app published or submitted for listing, with the listing link or the Marketplace review ticket). The Devpost form takes one bonus prize; since 15 December 2026 the entry selects Best Marketplace published app, with review ticket ECOHELP-197999 (submitted for listing, pending approval). Rovo, MCP and Teamwork Graph remain features shown in the video, and a participation prize.
- Judges' sites, as Atlassian staff answered: on the forum (topic 103823, 2026-11-11), the judges' demo sites include Rovo and Forge LLMs, and an installation link works on any site; in the Q&A webinar (2026-11-25), Rovo and Teamwork Graph are on there, the MCP tools are off until a judge switches them on, and an app listed on the Marketplace may be installed from there. The app still names the source when Rovo or Teamwork Graph is unavailable, and the main story of the video does not depend on either.
