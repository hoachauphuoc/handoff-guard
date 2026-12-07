# Shooting script (filming day)

`docs/VIDEO.md` says what the film shows and what the captions say. This file says how it is filmed: the windows, the site state each take needs, what is clicked and typed, what must be on screen, and how to reset for a retake. The site only moves one way (Blocked, then Clear, then drifted), so the takes are filmed in that order and the edit puts them back in step order.

Claude films it (owner's choice, 2026-11-27). Claude drives window A in the built-in browser pane of the Claude app and window B through Claude in Chrome, records each take with ffmpeg and builds the cut. The owner sets up the two windows once, leaves the mouse and keyboard alone until Claude reports, and watches the draft. The first run, on 2026-11-29, was the draft and the production rehearsal; takes whose screen text had changed were filmed again on 2026-12-06 and 2026-12-07 (`docs/PROGRESS.md`). On 2026-12-15 only the takes whose screen text changed since the draft are filmed again (`git diff` of `src/frontend`, `src/guide`, `src/handoff`, `src/rules` and `manifest.yml` against the draft commit).

One work item, MOBL-53 on one-atlas-hxpc.atlassian.net, carries the whole story: Blocked in step 1, Clear after the fix in step 3. Steps are those of `docs/VIDEO.md`. Atlassian staff asked for a video built on one journey (Q&A webinar, 2026-11-25).

## Windows

| Window | Signed in as | Where | Takes |
|---|---|---|---|
| A | The owner: project administrator of MOBL, the sender. The built-in browser pane of the Claude app (owner's choice, 2026-11-29: the extension never connected in a second Chrome profile) | The Claude app, maximized on the primary monitor; the cut crops the pane's tab and address bars | T1, T1b, T2, T5, T5h, T7, T8a, T9, T11, T10s and every reset |
| B | Meo Vat IT, the receiver. The Chrome profile whose Claude in Chrome is "Browser 1" | Full screen (F11), Jira at 110%; it is brought to the front for its takes, one monitor is enough | T3a, T3b, T6, T6b, T8b, T8c, T12 |
| C | Claude Code in a terminal that Claude opens, with the `handoff-guard` MCP server signed in as Meo Vat IT | Primary monitor, maximized | T4 |

Every panel step uses the production app, "Handoff Guard". The development app is still installed on this site; its panel was removed from MOBL-53 for both accounts ("More actions for Handoff Guard", Remove) on 2026-11-29, so only one panel is filmed. Claude never picks its panel or its agent, and never moves an item to "In Progress", where the development validator answers.

## Owner setup

Before the pre-flight (about 10 minutes):

1. Window A: in the Claude app's built-in browser pane, sign in to one-atlas-hxpc as yourself. Maximize the Claude app on the primary monitor.
2. Window B: the Chrome profile whose Claude in Chrome is connected ("Browser 1"), signed in to one-atlas-hxpc as Meo Vat IT. Allow the extension on that site when it asks.
3. Turn on Do not disturb (Win+N), and close mail and chat.
4. Tell Claude "xong".

When Claude asks, during the pre-flight (it names the tab):

5. Make Claude's MOBL-53 tab the active tab of the Chrome window, set Jira's zoom to 110% (Ctrl and +, until it reads 110%), then press F11.
6. Allow each prompt that comes up; each kind comes once.
7. Leave the mouse and keyboard alone until Claude reports (about 90 minutes), and do not bring the Claude app's chat over the pane. You can follow on your phone.

After: watch the draft (5 minutes), and reply "OK" or the numbers of the takes to film again.

Optional, before 2026-12-15: your Atlassian display name is on every card ("Handoff <your name> to Meo Vat IT"). Change it in your Atlassian profile if you do not want it in a public video.

## Pre-flight (Claude, while the owner is still there)

1. `list_connected_browsers` shows Meo Vat IT's Chrome. In each window only the display name is read from `/rest/api/3/myself`: the owner in A, Meo Vat IT in B.
2. Each window shows MOBL-53, and its panel reads Blocked with the four lines of S1. B is at about 1745×982 (110%, full screen).
3. The two windows are found by handle and title: the Claude app is A (the cut crops it to the pane), Chrome is B. A Chrome window whose title is not MOBL-53 has another tab active (step 5 of the owner setup).
4. A 3-second test capture of each window, by handle and with the cursor off, never of the whole desktop. One frame of each is looked at, at half size: the right window, sharp text, no notification, and no banner or overlay from the extension (if there is one, the cut crops it).
5. Teamwork Graph in window B: "Show everything", "Show handoff brief and Rovo tools", "Gather handoff context", then "People connected (Teamwork Graph)". People listed, or "returned nothing": T12 is filmed. "Could not be read": `forge logs -e production` is read and T12 is left out of the draft. A fault in the app's code is fixed in its own commit before the code freeze, and T12 is then filmed on 2026-12-15.
6. Rovo: the agent picker shows two identical "Handoff Guard" agents (production and development), so T9 starts from the production panel's "Explain with Rovo" and asks its question as the next message, and the edit cuts the first answer.
7. `claude mcp list` shows `handoff-guard` connected.

## Start state S1

MOBL-53 must be: status To Do, a description, due date 2027-01-15, the component `legacy-billing`, no label `launch`, assigned to Meo Vat IT, and a handoff from the owner to Meo Vat IT with no acknowledgement. It was set on 2026-11-27 and checked over MCP the same day. To set it again, in window A:

1. Status: To Do.
2. Assignee: Meo Vat IT.
3. Due date: 2027-01-15. Components: add `legacy-billing`.
4. Open the panel (the apps icon under the title, then Handoff Guard). Click "Show everything", pick Meo Vat IT under "Receiver", click "Prepare again", then "Yes, prepare again" (with no handoff stored, the button reads "Prepare handoff" and one click is enough). This names the owner as the sender and clears every acknowledgement.
5. The card must read **Blocked**, "Handoff <owner> to Meo Vat IT", and exactly these four lines, in this order:
   - Contradicts "Work ships by the end of 2026": due date 2027-01-15 is after 2026-12-31.
   - The receiver has not acknowledged "Work ships by the end of 2026".
   - Contradicts "Stop using the legacy billing component": component "legacy-billing" is not allowed.
   - The receiver has not acknowledged "Stop using the legacy billing component".

The same five steps are the reset for a retake.

## How a take is filmed

- The capture of the take's window starts in the background, in the same message as the browser actions: ffmpeg `gfxcapture` by window handle, cursor off, 30 fps, H.264 to `demo/video/<date>/<take>.mp4`. `gfxcapture` gives a frame only when the window changes, so an idle page never reaches a fixed length: the take is written as fragmented mp4 and ended by stopping ffmpeg, and the last fragment is lost (the end frame is read 2-3 s before the end). Each take starts and ends with a hover or scroll to force a frame. Idle time is missing from the take, so holds are frozen frames in the cut. `demo/` is git-ignored and never pushed. If `gfxcapture` fails in the test, `ddagrab` of that window's monitor is used instead. On 2026-12-07 `gfxcapture` gave no frames at all, so T8c and T9 were taken that way: the window brought to the front, `ddagrab` of the primary monitor with the pointer off, cropped to the window, and `-g 15` so a fragment closes every half second.
- The actions open with a 2-second wait, so the take starts after the capture does. A "hold" is a wait.
- Claude finds what it clicks by its text on the page, not from screenshots, and checks the end of each take the same way.
- A take whose end check fails is reset and filmed again, at most twice. After that it is skipped and reported.
- The system pointer is off in every capture. In window B the extension draws its own pointer where it clicks, and the cut keeps it. Red boxes in the cut mark the result of a click, never a guessed click target.

## Takes, in filming order

**T1. Step 1, the sender's view. Window A, S1.**
1. MOBL-53, the Handoff Guard panel. Hold 3 s on the Blocked card.
2. Click "Show everything". Scroll slowly to "Action list (one action per finding, worked out by the rule check)". Hold 3 s on the Sender, Receiver and Decision owner lines.
3. Scroll to "Suggested fixes" ("These edits would stop this work item contradicting its decisions:"). Hold 3 s.

End check: the four lines of S1 and the three owners.

**T1b. Step 1, the Decisions page. Window A, S1, before any Rovo draft or proposal exists.**
1. Project sidebar, "Decisions". Hold 3 s on the list, then scroll slowly through it.

End check: "Work ships by the end of 2026" and "Stop using the legacy billing component" are listed.

**T2. Step 4, the validator refuses. Window A, S1.**
1. On MOBL-53, click the status (To Do) and pick Architecture Review. If a screen opens, click its button.
2. Jira refuses the move and shows Handoff Guard's message: the findings in one paragraph. Hold 4 s, then close it.

End check: the status stays To Do.

**T3a and T3b. The preview and step 2: the refused read-back. Window B, S1.**
1. MOBL-53, the panel. It opens on "Say what you will do (read-back)".
2. In "Your read-back", type: `Work ships by the end of 2026: I will ship on 15 January 2027. Stop using the legacy billing component: understood.`
3. Click "Acknowledge all with this read-back".
4. Wait until the model's sentence is there (a few seconds), then hold 5 s.
5. For T3b, clear the box and do steps 2 to 4 again: a refused read-back acknowledges nothing. T3b is a spare; the cut uses T3a.

End check: "Not accepted" with the reason `Your read-back gives 2027-01-15, later than 2026-12-31, the latest date "Work ships by the end of 2026" allows.` Below it: the "Model-written" label and "Written by a model (Forge LLMs (Claude Haiku 4.5)). The reasons above are the rule check's; this sentence does not change them." If it reads "No model explanation: ..." instead, retry once. If that stays, keep the take (the panel names the source) and change the step 2 caption about Forge LLMs. The model's sentence differs from run to run; the reason above it comes from code and does not change.

**T4. Step 7, the same check over MCP. Window C, S1, before T5.**
1. Claude opens a maximized console window (conhost, titled HG-T4) in the repo folder running `claude "Run the handoff-guard check-handoff tool on MOBL-53 and show the verdict and the findings as the tool returned them." --no-chrome --allowedTools=mcp__handoff-guard__check-handoff`, captures it for about 75 s, then closes it. The prompt comes first because `--allowedTools` takes a list and would swallow it; `--no-chrome` skips the question about the Chrome extension, which otherwise leaves the window idle; `CLAUDE_CODE_CHILD_SESSION` is removed from the environment so no warning line shows. The console gives no frames to `gfxcapture`, so it is captured with `gdigrab` by window title, set topmost, cropped to even dimensions.

End check: the call to `check-handoff` with `issueKey: "MOBL-53"`, then Blocked and the four findings of T1. The cut crops away the welcome banner. No token, account or email may be on screen.

**T5. Step 3, the sender fixes the item. Window A.**
1. MOBL-53: due date 2026-12-15. Remove the component `legacy-billing`.
2. Reload and open the panel. Hold 3 s.
3. T5h: open MOBL-53's History (under Activity) so both edits show. Hold 2 s. The cut shows one frame of it as a still beside T5, tagged "Sender's two edits, Jira History (still)".

End check: the two "Contradicts" lines are gone, and the card reads Needs info with the two "The receiver has not acknowledged" lines.

**T6. Step 3, the accepted read-back. Window B. Only after T5.**
1. Reload MOBL-53 and open the panel.
2. Type: `Work ships by the end of 2026: I will ship by 15 December 2026. Stop using the legacy billing component: understood.`
3. Click "Acknowledge all with this read-back". Hold 4 s.

End check: "Acknowledged." beside both decisions, and the card reads **Clear** with no finding line.

**Reset of the acknowledgements, not filmed. Window A.** "Show everything", Receiver Meo Vat IT, "Prepare again", "Yes, prepare again". The item stays fixed, and the card reads Needs info.

**T6b. Step 3, "Or answer each decision". Window B, after that reset.**
1. Reload MOBL-53 and open the panel. Open "Or answer each decision".
2. Give 2027-01-15 as the date for "Work ships by the end of 2026", click "Confirm" beside "Stop using the legacy billing component", then "Acknowledge all with these answers". Hold 3 s on "Not accepted".
3. Change the date to 2026-12-15 and click again. Hold 4 s.

End check: accepted, and the card reads Clear.

**T7. Step 4, the Clear handoff goes through. Window A.**
1. MOBL-53 is Clear and assigned to Meo Vat IT. Click the status and pick Architecture Review. Hold 3 s on the new status.

End check: the status is Architecture Review. For another try, move it back to To Do first; it stays Clear.

**T8a, T8b and T8c. Step 5, drift. Window A, then B.**
1. T8a, window A: change the due date of MOBL-53 from 2026-12-15 to 2026-12-20, then open its History so the change shows ("Dec 15, 2026 → Dec 20, 2026"). The cut shows one frame of it as a still beside T8b, tagged "Sender, changing the due date (still)".
2. T8b, window B: reload MOBL-53 and open the panel. Hold 4 s, and click nothing.
3. T8c, window B, right after: type `Work ships by the end of 2026: I will ship by 20 December 2026. Stop using the legacy billing component: understood, it stays removed.` in the read-back box, click "Acknowledge again with a new read-back", and hold 4 s on Clear.

End check (T8b): "Changed since you acknowledged: due date moved from 2026-12-15 to 2026-12-20.", the finding that "Work ships by the end of 2026" needs to be acknowledged again, and the button "Acknowledge again with a new read-back".

End check (T8c): the card reads **Clear** again, with no finding line.

**T12. Step 5, Teamwork Graph. Window B, after T8. Only if the pre-flight saw it work.**
1. In the panel: "Show everything", "Show handoff brief and Rovo tools", then "Gather handoff context".
2. Scroll to "People connected (Teamwork Graph)". Hold 4 s.

End check: the people (or "returned nothing"), the note that no rule checks them, and "Source: Jira read as you, rule check, Teamwork Graph. Nothing in this section is stored."

**T9. Step 6, Rovo for an administrator. Window A.**
1. The picker shows two identical "Handoff Guard" agents, so the chat is opened from the production panel: "Show everything", "Show handoff brief and Rovo tools", "Explain with Rovo". The edit cuts the first answer.
2. Type, in plain words with no filter written out: `Only Highest priority work should go to review in MOBL. Write that as a filter, check what it would block, and draft it as a rule called "Only Highest priority goes to review".`
3. Wait for the counts code returned (open work items that match and that do not, and the keys that would turn Blocked), and for the answer that the draft is stored and not in force until it is confirmed on the Decisions page.
4. In the project sidebar, open Decisions. Under "Drafted with Rovo (not in force)": the filter, the count and the buttons "Confirm" and "Discard". Hold 3 s. Do not click Confirm.
5. After the take, click "Discard".

Rovo's words change from run to run; the counts come from code. Start a new chat for each try. The cut uses T9r (steps 1 to 3, filmed again on 2026-12-07) and T9b (step 4).

**T11. Step 6, "Find decisions with Rovo". Window A.**
1. On MOBL-53, in the panel, "Show everything". Under "Marked decisions not recorded yet", click "Find decisions with Rovo".
2. Wait for the agent's answer that the proposals are stored.
3. Reload the panel and click "Show everything". Hold 4 s on "Proposed by Rovo (not binding until you confirm)": each proposal's title, its evidence quoted from the description, the count of open work items it would contradict, "Confirm" and "Dismiss". Do not click Confirm.
4. After the take, click "Dismiss" on each proposal. T11b is step 3 filmed on its own.

**T10s. Step 7, the bounce report. Window A. The last take.**
1. On the Clear MOBL-53, click "Assign to me". Hold 3 s on the assignee. Within 7 days of the accepted read-back, work going back to the sender is a bounce, and the app keeps the handoff record as its evidence.
2. Decisions, "Show reports and history", then under "Handoffs that came back (bounce autopsy)" click "Look for bounced handoffs". Hold 4 s.

End check: the line "N Clear handoffs bounced: ..." names "MOBL-53 (returned to the sender on <date>)", with the causes counted below it. The date is the record's, in UTC, so it can be the day before in Vietnam: the take of 2026-12-07 shows 2026-12-06. Earlier demo runs on this site are listed too, which is why the cut labels it "History of demo runs on this site, not a result".

The closing card is drawn by the build (`CARD_CLOSE` in `scripts/video/build_cut.ps1`): "Rules decide. Models explain.", the five names the video shows, and "Install link: in the Devpost entry." No take is needed for it.

## After the takes: back to S1

Claude, in window A:
1. No Rovo draft on the Decisions page and no proposal in the panel.
2. MOBL-53 back to S1 (steps 1 to 5 of "Start state S1"), so the next filming day starts from it.
3. `check-handoff` on MOBL-53 gives Blocked with the four lines.

"Prepare again" clears the acknowledgements, so a bounce from an earlier run no longer counts. To film T10s again, film T6 to T10s again.

## If something differs

| What you see | Why | What to do |
|---|---|---|
| A fifth line on the card | A project rule is on, or the item differs from S1 | Compare the item with S1; the rules are on the Decisions page |
| "Prepare the handoff in the Handoff Guard panel first." on a move | No handoff is stored | Step 4 of S1 |
| The Clear item is refused with "The work item is assigned to someone who is neither the sender nor the receiver..." | Assigned to a third person | Assign it to Meo Vat IT |
| "No model explanation: ..." under the refusal | Forge LLMs did not answer | The panel names the source, so the take is still true. Retry once; if it stays, change the caption on Forge LLMs |
| The panel stays grey for 20-30 s | Jira's own token request was slow on 2026-11-25, not the app | Wait or reload; the cut drops the wait |
| The accepted read-back is refused | The edit of T5 was not saved, or the panel was loaded before it | Reload, check the due date and the components |
| MOBL-53 not listed in T10s | More than 7 days since the accepted read-back, or the handoff was prepared again after it | Film T6 to T10s again |
| "Teamwork Graph could not be read just now." in T12 | The graph did not answer (seen over MCP on 2026-11-27) | Leave T12 out; Claude reads the logs |
| A banner or overlay from the extension in the test frame | Claude in Chrome marks the page it drives | The cut crops it; if it covers the panel, Claude tells the owner |
| The window title is not MOBL-53 | Another tab is active in that window | The owner makes Claude's tab active (owner setup, step 4) |

## Captions

English captions and a voice-over that reads each caption (owner's choice, 2026-11-29; captions only before that). The voice is the owner's: one line per caption in `voice\` in the takes folder (`NN.wav`, with the words it says in `NN.txt`), and the build stops when a caption no longer matches the words of its line, so a changed caption is recorded again. Without that folder the build reads the captions with Windows text-to-speech (Microsoft David). When a line needs longer than its shots, the last shot holds its frame. The words are the Captions column of `docs/VIDEO.md`, word for word: at most two lines on screen at a time, each line on screen for at least 1.5 s.

## The cut

- A script in `scripts/video/` builds the cut from the takes in `demo/video/<date>/`, a list of in and out points per take, and the captions file.
- `scripts/video/build_cut.ps1` reads `scripts/video/edl.csv`. Per segment it gives:
  - the take, in and out, speed and hold;
  - the full-width strip taken from the take (`base`, where it starts: 148 for the pane takes filmed before 2026-12-06, 90 after, when the pane's address bar had moved into its top row; 112 for the Chrome takes; 0 for the console);
  - a zoom region and the time it is reached;
  - red boxes on the result lines;
  - the band's step and whose screen it is;
  - a crossfade;
  - the label and the caption;
  - a `pair`: a still of the other person's screen beside the take, cut from one frame of another take, with its tag (T5h beside T5, T5 beside T6, T8a beside T8b). The person acting is large with a red border.

  The points were picked from gridded frames of each take. Long waits (the panel loading, Rovo thinking) are sped up, and each Rovo answer is then held zoomed so it can be read.
- The frame layout comes from an earlier film of the owner's:
  - a dark band on top with "Step N of 7" and whose screen it is;
  - the picture in 1920×884;
  - a 140 px caption bar below, so a caption never covers the panel;
  - 0.4 s crossfades at each step change;
  - a title card, a figure card (37-44%, Jeong et al. 2009), and a closing card.

  Boxes mark results only, never a guessed click target.
- The Chrome takes carry marks of the extension that drove them. `scripts/video/find_labels.py` finds its orange action labels ("Clicking", "Typing", "Finding on page") and writes a copy of each take to `clean\` beside the takes, which the build uses in its place. In the copy, each frame that shows a label gets its own patch, because the page under a label often moves: the same rectangle from a nearby frame without a label, lined up with the page if it scrolled, or the rows to the right of the label carried across, whichever matches the page around it best; a line that runs on under the label (a button's edge, a field's focus line) is carried across. The patch covers only what the label covers in that frame. The extension slides a label from one action to the next over a few frames, which a search at ten frames a second misses, so a last pass over every frame patches a label wherever it is left. Frames where the label has gone stay as filmed, and `label-masks.csv` records each covered spot for the frame check. The extension's own pointer is kept. Its border, which glows into the window edges, is cut off by a 1.035× crop of those takes. The pane takes are cut around the pane's own labels instead. On T10s, a `ddagrab` take of the pane, the copy came out with frames shifted, so its two "Clicking" labels were covered by hand with patches from the frames next to them (2026-12-07).
- ffmpeg burns in the captions and puts the labels of `docs/VIDEO.md` on the validator, MCP and bounce shots.
- Output: 1920×1080, 30 fps, H.264 with the voice track (AAC, brought to about -16 LUFS with true peaks under -1.5 dB), 4:45 or less, and the captions as an English `.en.srt` file beside it.
- Before the owner sees it, the cut is checked at one frame every 0.5 s, and at 0.1 s around each join, zoom, box and covered spot: no caption hides panel text, no email or token is visible, no extension label or border shows, no patch shows as a block or erases the pointer, every zoom and box lands on its line, and no box edge crosses text.

| Step in the band | Takes | On-screen label |
|---|---|---|
| Cards, then "Preview: the read-back" | title, figure, T3a | |
| Step 1 of 7: Blocked | T1, T1b | |
| Step 2 of 7: The read-back | T3a | |
| Step 3 of 7: Fix, read back, Clear | T5 (still of T5h), T6 (still of T5), T6b | |
| Step 4 of 7: Workflow validator | T2, T7 | T2: "Before the fix: Blocked (shown for comparison)". T7: "After the fix and the read-back: allowed" |
| Step 5 of 7: After the handoff | T8b (still of T8a), T8c, T12 | |
| Step 6 of 7: Rovo drafts, a person confirms | T9r, T9b, T11, T11b | |
| Step 7 of 7: MCP and bounce | T4, T10s, then the closing card | T4: "Before the fix: Blocked, over MCP with the caller's own Jira permissions". T10s: "The sender takes MOBL-53 back after a Clear handoff", then "History of demo runs on this site, not a result" |

If the film runs long, cut in the order `docs/VIDEO.md` gives.

## Recording

- Nothing private on screen: the captures take only the two Jira windows and the terminal, by window handle, or the window's rectangle of the primary monitor when `ddagrab` is used.
- Do not open the Jira profile menu (it shows the email). No other person's data on screen.

## After filming

- Claude sends the draft to the owner. The takes and cuts stay in `demo/video/`.
- The owner uploads the final video to YouTube as public and replaces the link in the Devpost entry.
- What happened goes into `docs/PROGRESS.md`.
