import { describe, expect, test } from "bun:test";
import {
  selectAntigravityRoute,
  selectModelRoute,
} from "../agent-evals/model-policy.ts";

describe("selectModelRoute (Claude / Codex)", () => {
  test("selects configured Claude and Codex routes at their permitted efforts", () => {
    expect(selectModelRoute("claude-code")).toEqual({
      agent: "claude-code",
      model: "claude-opus-5-6",
      effort: "xhigh",
    });
    expect(selectModelRoute("claude-code", "claude-opus-5-6", "high")).toEqual({
      agent: "claude-code",
      model: "claude-opus-5-6",
      effort: "high",
    });
    expect(selectModelRoute("codex", "gpt-6.3-astra", "persistent")).toEqual({
      agent: "codex",
      model: "gpt-6.3-astra?reasoningEffort=persistent",
      effort: "persistent",
    });
    expect(selectModelRoute("codex")).toEqual({
      agent: "codex",
      model: "gpt-6.3-astra?reasoningEffort=xhigh",
      effort: "xhigh",
    });
  });

  test("rejects unapproved models, efforts, and unknown agents", () => {
    for (const [agent, model, effort] of [
      ["claude-code", "claude-opus-5-6", "medium"],
      ["claude-code", "claude-opus-5-6", "persistent"],
      ["claude-code", "claude-opus-5-5", "xhigh"],
      ["claude-code", "claude-fable-5-2", "xhigh"],
      ["codex", "gpt-6.3-astra", "high"],
      ["codex", "gpt-6.3-astra", "max"],
      ["codex", "gpt-6.1-sol", "xhigh"],
    ])
      expect(() => selectModelRoute(agent, model, effort)).toThrow(
        "Model policy:",
      );
    expect(() => selectModelRoute("unknown-host")).toThrow();
  });
});

describe("selectAntigravityRoute (Gemini 4)", () => {
  test("defaults to gemini-4-neon at xhigh and permits configured efforts", () => {
    expect(selectAntigravityRoute()).toEqual({
      agent: "antigravity",
      model: "gemini-4-neon",
      effort: "xhigh",
    });
    expect(selectAntigravityRoute("gemini-4-neon", "high")).toEqual({
      agent: "antigravity",
      model: "gemini-4-neon",
      effort: "high",
    });
  });

  test("rejects unconfigured Antigravity models and disallowed efforts", () => {
    expect(() => selectAntigravityRoute("gemini-2-flash")).toThrow();
    expect(() => selectAntigravityRoute("gemini-4-neon", "max")).toThrow();
    expect(() => selectAntigravityRoute("gemini-4-carbon")).toThrow();
    expect(() => selectAntigravityRoute("gemini-4-hydrogen")).toThrow();
  });
});
