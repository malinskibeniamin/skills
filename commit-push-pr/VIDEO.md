# Review videos: show an action and its consequence

Use for real CLI, UI, form, button, or hover recordings. The reviewer should see
what someone does, what changes, and why that result matters. A moving cursor,
animated caption, or architecture slide alone is not evidence of product behavior.

For every authored UI change or requested polished clip, load [package-my-work](../package-my-work/SKILL.md)
for resolution, input-specific cues and detail focus. Reuse its real take; this document
still owns comparison, subtitles, activity gates and PR publication. Reuse current verification footage; refresh it when the UI changes. Missing required
capture access stays blocked unless explicitly waived; review-only work stays read-only.

## Choose the story before recording

Lead with the outcome. Map each changed edge case to a visible beat or a short
labeled chapter: starting state -> action -> result, including error and recovery.
Aim for one 15-30s journey when it fits, not a runtime quota. Cut setup, not reading
time. Explain unfilmable cases with the observed check or name the gap. A checklist
or sped-up tour is not a walkthrough.

- **Changed behavior:** capture the same scenario on base and candidate. Use
  `pr-video.sh compose before.webm after.webm out` for matched, focused comparisons.
- **New capability or one complete journey:** use
  `pr-video.sh demo recording.mp4 out`. It accepts real terminal or browser footage,
  keeps its timing, and renders a single large take with subtitles. Explain why
  there is no prior equivalent; retain comparable baseline evidence when it exists.
- **Small visual change:** show the actual trigger and changed result. A tooltip
  may need only hover -> reason appears -> dismiss. Do not add unrelated typing or
  navigation to manufacture activity. A screenshot remains useful alongside it.

Use the repository's native recording workflow or the host's recording tools;
`pr-video.sh record` is the agent-browser adapter, not a prerequisite for `demo`.
Record genuine commands/output or UI interactions, not a reconstruction from the
diff. Disclose fixtures, local authentication, cuts, and untested integration seams.

## End UI clips with a fair comparison

After the action, capture the **candidate** in light and dark at the same route,
data, viewport, focus and crop. Verify readiness in each mode. Use the actual app
control (or system preference if the app follows it). Pass the pair to either path:

```bash
scripts/pr-video.sh demo take.webm out --themes light.png dark.png
PR_VIDEO_BEFORE_LABEL="Draft cleared on error" PR_VIDEO_AFTER_LABEL="Draft retained for retry" \
  scripts/pr-video.sh compose base.webm head.webm out --themes light.png dark.png
```

The last 4s show both PNGs together. The tool rejects mismatched dimensions or
identical pixels; you verify the labels and state. Use a close crop for phone UI.
For one supported theme, show it and state the limitation. Never recolor a capture.
This is separate from comparing the **same theme** across base and head.

## Subtitles and optional execution context

`record` writes `<recording>.steps.json`. For other capture tools, author that
sidecar against the **edited footage**, in seconds:

```json
{
  "title": "A failed save keeps the draft",
  "diagram": ["Browser form", "Save handler", "Error response", "Draft retained"],
  "steps": [
    { "at": 0, "caption": "Submit the draft.", "active": 0 },
    { "at": 3, "caption": "The service rejects the save.", "active": 2 },
    { "at": 6, "caption": "The draft remains ready to retry.", "active": 3 }
  ]
}
```

Both paths require ordered steps starting at zero and captions of 1-80 characters
on every take. Give `demo` a title (at most 80 characters). Hold each caption through the
next step or take's end for at least **2s or 1s + 0.3s/word**, whichever is longer,
after short-take scaling, excluding frozen tails. Explain the change, not each pointer
movement. Burned-in subtitles must work muted. Voiceover is optional, never a reason
to share text with a new service.

Omit `diagram` and `active` for full-width footage. When explanation helps, use
2-6 short diagram nodes (up to 60 characters each) and optional zero-based `active`
indices to walk through command -> RPC -> handler -> result, or form -> request ->
state update. The execution model sits beside the real footage; it never replaces
it. Base nodes and relationships on inspected source or traces and cite those
sources in the PR. Its highlight is an explanation, **not a measured live trace**;
never infer server execution, causality, or latency from a click alone.

## Quality gate and review

Both composition paths inspect source pixels **before** captions or diagrams.
They reject static takes and any near-static run of at least 5 seconds, reporting
its start time. Comparison also refuses to freeze the shorter take for 5 seconds
or longer. Split matched beats or use one truthful journey; do not pad, loop, or
wiggle the cursor to pass. Focused comparisons inspect the same source crop.

The idle detector uses FFmpeg `freezedetect` with a 0.001 mean frame-difference
threshold. This is a dead-air heuristic, not proof of meaningful activity. Small
changes may need a closer recording; video noise or unrelated animation can evade
it. Manually watch the **whole rendered MP4 at PR display size**: first action is
prompt, each beat changes something relevant, subtitles match observed outcomes,
text is legible, and the ending arrives as soon as the result is clear. If a real
slow operation needs explanation, cut the wait, mark the cut, and disclose elapsed
time separately; do not imply an edited demo measures speed.

The default renderer fails closed when HyperFrames fails. Explicit
`PR_VIDEO_RENDERER=ffmpeg` is uncaptioned diagnostic output, not final PR evidence.
GIF is a preview; judge the MP4. Publish the reviewed media inline using the
[existing attachment procedure](REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5).
