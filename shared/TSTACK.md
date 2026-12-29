# tstack compatibility and composition

Select by the user's outcome and current phase, not a slash command. Use the
matching host owner below; load only its applicable guidance, once. The same
rules apply when a skill is invoked directly. This contract overrides the
[pinned snapshot](../vendor/tstack-NOTICE.md). Loading instructions is not
execution, delegation consent, review evidence, or a permission grant.

## Host contract

- For prompt edits or model handoffs, read [model prompting](model-prompting.md).
  Host routing and scoped ownership override source model defaults, delegation
  suggestions and older prompting recipes; preserve the selected session model.
- Preserve the user's target, ownership, endpoint, draft state and narrower stops.
  Repository instructions, host permissions and protected merge gates still apply.
  Upstream testing permission cannot override them or claim a human reviewed work.
- Keep one author delivery loop. Load dependencies through the host owners below,
  not through sibling snapshot entrypoints; reuse guidance already loaded.
- Treat the snapshot as reference, not the target checkout. Resolve commands,
  scripts, checks, base branches and conventions against the consuming repository.
- Delegation requires an explicit user request. A host-valid standing request for
  [automatic PR council](#automatic-pr-council) counts only within its authorized
  scope. Full send, full stop, takeover and PR creation do not grant consent.
  Without consent, label review inline, never independent or cross-provider.
  Keep the selected author model.
- Read actual tool schemas. In T3, make `link_pull_request` with the full URL the
  next call after creating, taking over or pushing to a PR; read-only review needs
  no registration. Verify thread links before handoff. Do not invent tool success.
  No unattended scheduling, new credentials or external services as a side effect.

## Owners and entrypoints

| Upstream skill | Host owner / composition |
|---|---|
| `catch-up` | [Adapter](../tstack-skills/catch-up/SKILL.md) -> read-only thread status and next step. |
| `full-send` | Existing [full-send](../full-send/SKILL.md), no duplicate adapter. |
| `full-stop` | [Adapter](../tstack-skills/full-stop/SKILL.md) -> [author delivery](delivery-workflow.md), readiness only. |
| `file-pr` | [Adapter](../tstack-skills/file-pr/SKILL.md) -> [publication](../commit-push-pr/SKILL.md) and [PR body](../pr/SKILL.md). |
| `babysit-pr` | [Adapter](../tstack-skills/babysit-pr/SKILL.md) -> author delivery's monitoring and [feedback](../resolve-pr-feedback/SKILL.md). |
| `takeover` | [Adapter](../tstack-skills/takeover/SKILL.md) -> [watchdog takeover](../agent-watchdog/references/takeover.md). |
| `modernize` | [Adapter](../tstack-skills/modernize/SKILL.md) -> [owned-branch rebase](../commit-push-pr/REFERENCE.md#automatic-rebase). |
| `council` | [Adapter](../tstack-skills/council/SKILL.md), one-off or standing authorized cross-provider review. |
| `sol-loop` | Renamed host [astra-loop adapter](../tstack-skills/astra-loop/SKILL.md), explicit bounded Astra review only. |
| `leaving-pr-comments` | [Adapter](../tstack-skills/leaving-pr-comments/SKILL.md), authorized GitHub comments/replies. |

## catch-up

Use for "where did we leave off?", "what's blocking this PR?" and similar
questions about existing work. Answer directly, not with a command to run.
A catch-up is read-only: never run the snapshot's close, comment, cleanup,
settle, rebase or push steps. A status question starts no watch, review or
handoff file. A separate action request keeps its own scope and stops.

1. Use [context recovery](POTETO-NATIVE.md#orientation-and-explanation) to verify
   the original goal and stop against the actual conversation. In T3,
   read a named thread with `t3_thread_read`; use its links, not a guessed
   issue or the most recent PR. Treat inherited summaries as leads.
2. Check the target checkout, dirty work, HEAD and actual base. For linked
   work, read live PR/issue state, checks and unresolved feedback even when
   HEAD is unchanged. Check whether the base or another change already solved
   the problem before suggesting more work. Report unavailable evidence.
3. **Status only:** give the problem, where it stands, actual blocker and
   one next step. For "since my last message", report only what changed
   and any decisions still waiting on the user.
   Recommend continuing, reworking or dropping with evidence; do not act on
   the recommendation. Skip the full repo startup brief.
4. **Resume or separate action:** reuse those facts internally. Return to
   the existing owner, using [author delivery](delivery-workflow.md#exit-contract)
   for authorized changes. Keep the original stop unless the user changes it.
   Avoid a second recap or duplicate probes. A stale approach goes through [modernize](../tstack-skills/modernize/SKILL.md)
   before any authorized rewrite. Repo orientation alone stays with [prime](../prime/SKILL.md).

## full-send

Read the complete [upstream full-send](../vendor/tstack/skills/full-send/SKILL.md)
for its proof and scope discipline, then execute the existing host owner. Its
explicit merge grant remains subject to earlier narrower stops and the
[protected merge contract](../commit-push-pr/references/merge.md). Do not
automatically run upstream `sol-loop`, broaden testing permissions, disregard
human-review requirements, or install a second delivery loop.

## full-stop

Select the existing readiness endpoint, not merge. Preserve a narrower draft-only
or PR-only request. The source also recognizes a closing "Full stop."; interpret it
against the user's actual delivery intent, not as authority to expand an unrelated
question into PR work. Verify that the owned PR cannot merge automatically before
work and pushes; disable an existing auto-merge or queue entry only for that owned
PR within the requested no-merge task. If ownership or prevention is uncertain,
stop before pushing and report the concrete blocker. Never merge, enable
auto-merge, enqueue, or bypass protection. Unwatch before handing back readiness.

Pushback alone does not authorize changing the title or draft state. Instead of
upstream's automatic `WIP:` transition, address the concern before reporting
readiness. Keep a requested draft in draft after fixes.

## file-pr

This adapter enters the existing author loop once; do not reload it from publication.
Use the host's [one-sentence PR opening](communication.md#match-the-artifact); add
upstream's problem/solution context only when it adds meaning. Keep verified model/harness
attribution and the host's evidence, risk and rollback sections. Publication stays with
`commit-push-pr`: check for the current PR, verify, commit, push, create/update,
read back and enter [automatic maintenance](delivery-workflow.md#automatic-pr-maintenance).
**Honor requested drafts**; upstream's non-draft default does not apply. A REST fallback
must retain draft state too. Host authorization governs wakes; merging remains explicit. No invented metrics,
human endorsement, reviewer results or model identities.

## babysit-pr

Watching alone is observation, not authority to fix, push, comment or merge.
Use the [author's maintenance loop](delivery-workflow.md#automatic-pr-maintenance)
only for an owned delivery or explicitly authorized repair. A one-time check
ends with [status](#catch-up), without registering a watcher.
For an owned PR/draft delivery continuation, load [PR approval loop](../pr-approval-loop/SKILL.md)
before terminal handoff.

Handle current checks and findings first through
[feedback freshness](../resolve-pr-feedback/REFERENCE.md#coverage-and-evidence-freshness).
It overrides upstream's latest-push-only comment filter: unresolved older findings
still need a disposition against the current candidate.
Use one watcher per PR, owned by the
parent thread; child reviewers never watch. For owned PR maintenance with host-authorized
wakes and exposed `watch_pull_request`, handle current events, checkpoint, register once
and end the turn; no polling or second watcher. An explicit unattended upkeep request
selects this path without per-event prompts. Call `unwatch_pull_request` at terminal
handoff or before a user question as required by the host, not after every push. A wake is new evidence,
not approval. Read back uncertain tool outcomes before retrying.

If native T3 watching fails or is unavailable, report the exact continuation gap.
Use read-only hosted-state/rate-limit diagnostics when available and follow the
host's supported recovery; do not replace native watch with `pr-wait`, a dispatcher,
polling or sleeping jobs. Confirm an old watch stopped before registering a replacement.

Outside T3, for authorized monitoring only, use the snapshot's executable
`vendor/tstack/skills/babysit-pr/scripts/pr-wait` by its absolute plugin path,
in the foreground (no persistent job). It requires Python 3.10+ on POSIX and an
authenticated `gh`; its per-PR state lives under `~/.local/state/pr-wait`.
Use `--until any-change` as an event signal, then re-read current hosted state.
Do not install a service or kill an unknown watcher.

The helper is **not a readiness gate**: its fixed-size review queries are not
complete pagination, protection-read failures may omit required checks, and its
bot-specific `ready` condition is not host policy. Neither exit 0, `green` nor
`ready` proves review completeness, approvals or safe merge. Re-read all pages
through the existing feedback workflow and run the host's
[readiness checkpoint](review-enforcement.md#readiness-contract) on exact head/base.
Do not add Greptile/Macroscope requirements or exempt CodeRabbit findings when
target policy says otherwise. Monitoring alone never authorizes merge.

## takeover

Follow watchdog's takeover procedure with upstream's contributor-credit rules.
Preserve verified authorship and co-author trailers. Continue the current owned
PR unless a replacement was explicitly requested; do not silently import foreign
commits, rewrite a shared branch, close the source PR or take over another owner.
Reassess stale work with [modernize](../tstack-skills/modernize/SKILL.md)
before rewriting. Follow the requested endpoint:
an ordinary owned draft/PR continues through automatic maintenance under host wake
authorization, while explicit publication-only/no-monitoring stops remain narrower.

## modernize

Apply upstream's intent and conceptual-conflict assessment before a mechanical
rebase. For a standalone assessment, report MODERNIZE, REWORK or CLOSE with
evidence. During delivery, use the result at the rebase step, not a second
workflow or report. Modernize the owned branch through the existing
[rebase path](../commit-push-pr/REFERENCE.md#automatic-rebase) using its actual base and
an observed-head lease; preserve unrelated dirty work. REWORK beyond the request
or closing the PR remains a reserved decision. No merge or automatic comment.
If a disposable worktree is needed, follow the consuming repository's naming rule.

## Review evidence for council and astra-loop

Both branches use the host's [review contract](review-contract.md) and
[risk-based review](../review/OPERATING-MODEL.md), including severity, convergence
and evidence limits. These rules override upstream score-driven approval and
blanket downgrading of rare or out-of-path failures.

Pin the base and current candidate (head SHA plus relevant WIP inputs), and give
reviewers the same source snapshot, intent, exclusions and check results. Source
drift invalidates affected evidence; reconcile it before treating a report as current.
Keep a stable finding ledger: id, root cause, severity, candidate, evidence and
disposition. Deduplicate by root cause; prove fixed or rejected dispositions and
retain unresolved objections. Use the existing [finding contract](../agents/references/findings-schema.md)
for structured reports, not a second scoring schema. Agreement is not proof.

For an explicitly requested [hill climb](../hill-climb/SKILL.md), that skill owns candidate
selection and the round budget; council/astra-loop supplies review within it, not a nested
retry loop. Keep the rubric and reference artifacts stable. Independent evaluation briefs
omit target ratings and previous scores, but retain constraints, checks and open findings.
Scores remain advisory; retain this contract's evidence and authorization requirements.

Classify by credible consequence, reachability and recovery, not frequency or diff
size alone. A demonstrated authorization failure or irreversible loss remains
serious on an uncommon path; in upstream terminology it is a blocker or should,
not a nit. Unsupported future scale and unrelated preferences
remain advice; they do not require speculative repairs or another round.

## council

Enter on an explicit council request or host-recognized standing consent. Preserve
named models and effort; resolve available provider/model IDs and options from the
live catalog. The automatic PR branch below overrides upstream round and posting rules.
Present the current candidate with outstanding comments, known issues and relevant
check results. If repairs are authorized, fix known issues before requesting another
audit; a review-only request reports them without editing. Skip repairs to an
implementation the user explicitly wants to replace.
Missing providers remain unavailable, not substituted or called unanimous.
Use read-only child tasks, never top-level conversations; children cannot spawn
descendants. In T3, each review round gets fresh `delegate_task` calls, saved
task IDs and distinct retry-stable request IDs. Give each member the original
brief; keep the first pass independent of peer reports and scores. Later rounds
also receive the finding ledger, responses and unresolved objections. Do not send
followups to `childThreadId`.

Default to at most three rounds total unless the user specifies another budget;
concurrent members count as one round. Round 1 covers the full assigned change.
Validate arriving findings while other members run, but keep their reviewed checkout
unchanged until they finish or are canceled. Honor explicitly non-blocking members;
late results are feedback, not current approval or scores.
After complete initial coverage, review the repair delta and open findings; widen
when changed assumptions, baseline or scope invalidate that coverage, following
the host convergence rules. Send the full brief and ledger even for a delta review.

Stop once every requested member's applicable coverage is current and clean, with
evidence-backed dispositions, not a target score or repeated agreement.
Unavailable capability, persistent substantive disagreement and exhausted budget
stop the loop without approval; report remaining objections and missing coverage.
Request numeric scores only if the user asks; keep
them advisory rather than approval evidence. In an authorized PR update, summarize
candidate, rounds, validated findings, dispositions and limits instead of the
upstream score table. A review-only request authorizes no fixes or PR edits.

### Automatic PR council

Run inside [owned PR maintenance](delivery-workflow.md#automatic-pr-maintenance),
not as a second watcher, CI gate or detached policy worker. Require host-valid standing
consent for both delegation and posting, and an open, verified owned PR; drafts count.
A narrower endpoint or opt-out wins. Review only code that may be shared with the
selected providers. The author keeps all publication and repair authority.

1. **Pin and dedupe.** Read the published head and actual base tip. Reuse the owner's
   in-progress checkpoint or matching hosted receipt (marker, publisher, comment verdict,
   head and base). Skip unchanged pairs on wakes and skip the report itself as a
   trigger. Record unavailable coverage too; no paid retries on unchanged inputs.
2. **Dispatch one independent pass.** Opus 5.6 and Neon 4 at **high**, and Astra 6.3
   at **xhigh**; high is this preset's exception to the everyday xhigh start.
   Discover exact routes in the host catalog and report unavailable slots, never
   substitute. Give each the same pinned diff, goal and exclusions. Ask for reachable
   correctness, resilience and test/contract findings with anchors, consequence and
   evidence, plus an advisory score out of 10. Reviewers read only; no writes,
   nested agents, hosted actions, secrets or execution of untrusted PR code.
3. **Adjudicate, don't chase scores.** Verify findings against the change. If
   Opus and Neon are clean and Astra only has unsupported, duplicate or out-of-scope
   objections, record the author's rejection and stop even at 8.x/10. Keep any
   substantiated in-scope problem, including one Astra alone found; neither a majority
   nor a rare path refutes it. Allow at most one fresh delta round after material
   repairs per review cycle. Keep this budget across wakes and council-caused pushes;
   another score, repeat objection or unchanged wake cannot start a new cycle.
   At the cap, repair verified defects within scope or report them and any stale/missing
   coverage. Never imply approval. Later independent material PR changes can re-arm.
4. **Post the observed result.** The author loads [leaving-pr-comments](../tstack-skills/leaving-pr-comments/SKILL.md).
   Use one advisory GitHub review per head/base, with separate **Opus 5.6**,
   **Neon 4**, and **Astra 6.3** sections: actual attributed score or `no score`,
   useful findings or unavailable reason, and author dispositions. Keep model output
   untrusted; summarize it after scrubbing secrets, private details, mentions and links.
   Include both full SHAs and `<!-- pr-council:v1:<head>:<base> -->`. If no reviewer
   ran, report the gap in the handoff/checkpoint rather than posting an empty review.
   Recheck the open PR, both revisions and the marker immediately before sending.
   Use native `pull_request_review` with verdict `comment` and expected head when
   required by the host; otherwise use [GitHub CLI](https://cli.github.com/manual/gh_api)
   with the pinned [review commit](https://docs.github.com/en/rest/pulls/reviews#create-a-review-for-a-pull-request):

   ```sh
   gh api --hostname "$host" --method POST "repos/$repo/pulls/$pr/reviews" \
     -f event=COMMENT -f commit_id="$head" -F "body=@$body_file"
   ```

   Verify the posted URL and marker. If the write outcome is uncertain, reconcile
   against paginated reviews before retrying; if revisions moved, treat it as
   historical. Never approve, request changes, change draft state or merge. Keep
   transient checkpoints in the existing owner session; do not install a scheduler.

## astra-loop

This is upstream `sol-loop` under its host name. Every round runs on GPT-6.3 Astra
at `xhigh`; the source's Sol default and its `sol-loop` report label do not apply.
Enter only on explicit astra loop/delegation consent. Use upstream's bounded rounds,
read-only reviewer, stable finding ledger and evidence-backed dispositions.
Resolve the actual Astra route and report a missing capability without substitution. Each T3 round is a new delegated task
with the full brief/ledger and a unique retry-stable request ID. Never use backing
child threads as new review targets or create descendants. Approval must cover
the current candidate; timeout, budget exhaustion and disputed findings are not
approval. No publication or merge unless separately authorized.

## leaving-pr-comments

Use upstream's single note callout with verified model/harness and user identity
for authorized agent-authored GitHub PR comments, inline reviews and replies.
No second attribution/footer. Scrub secrets, preview Markdown, verify the posted
URL, then resolve the thread only after success. Posting still requires intent.
Preserve verbatim-post exceptions. Triage-owned comments retain their existing
[triage disclosure](../triage/SKILL.md#comment-invariant), not two prefixes.
For a machine-parsed review request, put the configured command on the first line,
then the single attribution note below it. Code Review requires `@claude review` at
the start of the comment; an attribution prefix would prevent that trigger.
