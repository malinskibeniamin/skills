// Dependency-free provider validation: these scripts also run from installed plugins.
export type ObjectValue = Record<string, unknown>;
export function object(value: unknown): ObjectValue {
  if (!value || typeof value !== "object" || Array.isArray(value))
    throw new Error("Malformed provider response");
  return value as ObjectValue;
}
export function text(value: unknown): string {
  if (typeof value !== "string") throw new Error("Missing provider string");
  return value;
}
export function flag(value: unknown): boolean {
  if (typeof value !== "boolean") throw new Error("Missing provider boolean");
  return value;
}
export function list(value: unknown): unknown[] {
  if (!Array.isArray(value)) throw new Error("Missing provider list");
  return value;
}
export function count(value: unknown): number {
  if (typeof value !== "number" || !Number.isInteger(value) || value < 0)
    throw new Error("Missing provider count");
  return value;
}

export const claudeReviewName = "Claude Code Review";

// The checks CLI has no run ID, so a name collision must stay blocking.
export function singleClaudeReview<T extends { name: string }>(checks: T[]) {
  const reviews = checks.filter((check) => check.name === claudeReviewName);
  return reviews.length === 1 ? reviews[0] : undefined;
}

// Neither review service is evidence that a build or test succeeded.
export function isCiContext(name: string) {
  return (
    name.trim() !== "" &&
    name !== claudeReviewName &&
    name !== "Claude Approvals"
  );
}

// https://code.claude.com/docs/en/code-review-pull-requests#check-run-output
// GitHub assigns the app slug (https://github.com/apps/claude).
// Earlier lines may include filenames and other untrusted PR content.
export function cleanClaudeReviewId(value: unknown, head: string) {
  try {
    const run = object(value);
    const output = object(run.output);
    const id = count(run.id);
    if (
      !Number.isSafeInteger(id) ||
      id === 0 ||
      run.name !== claudeReviewName ||
      object(run.app).slug !== "claude" ||
      run.head_sha !== head ||
      run.status !== "completed" ||
      run.conclusion !== "neutral" ||
      output.annotations_count !== 0 ||
      /^Code review (?:not repeated|skipped)/i.test(text(output.title))
    )
      return;
    const last = text(output.text).split("\n").at(-1);
    const marker = last?.match(/^<!-- bughunter-severity: (.*) -->$/)?.[1];
    if (!marker) return;
    const counts = object(JSON.parse(marker));
    if (
      Object.keys(counts).length === 3 &&
      counts.nit === 0 &&
      counts.normal === 0 &&
      counts.pre_existing === 0
    )
      return id;
  } catch {
    // Incomplete output or malformed JSON is not a clean review.
    return;
  }
}
