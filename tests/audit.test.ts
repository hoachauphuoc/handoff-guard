import { describe, expect, it } from "vitest";
import { AUDIT_CAP, appendEvent, auditText, lastGateRefusal, monthCounts, type AuditEvent } from "../src/audit";

const ev = (at: string, action: AuditEvent["action"]): AuditEvent => ({ at, who: "u1", action, ref: "OPS-1" });

describe("auditText", () => {
  const rule = (ref: string): AuditEvent => ({ at: "2026-11-18T00:00:00Z", who: "u1", action: "rule_changed", ref });
  it("says which check was switched on or off, by its label", () => {
    expect(auditText(rule("requireIfThen on"))).toBe('switched on the check: Require a contingency written as "if … then …".');
    expect(auditText(rule("requireContingency off"))).toBe("switched off the check: Require a contingency from the sender.");
  });
  it("reads lines stored with the old words the same way", () => {
    expect(auditText(rule("requireIfThen released"))).toMatch(/^switched on the check/);
    expect(auditText(rule("requireIfThen retired"))).toMatch(/^switched off the check/);
  });
  it("names the work item a workflow gate refusal was about", () => {
    expect(auditText({ at: "2026-12-15T10:00:00Z", who: "", action: "gate_refused", ref: "MOBL-53" })).toBe("refused a transition of MOBL-53.");
  });
  it("keeps the id for every other action", () => {
    expect(auditText(ev("2026-11-18T00:00:00Z", "decision_added"))).toBe("added a decision (OPS-1).");
  });
});

describe("appendEvent", () => {
  it("puts the newest first and never grows past the cap", () => {
    let list: AuditEvent[] = [];
    for (let i = 0; i < AUDIT_CAP + 5; i++) list = appendEvent(list, ev(`2026-11-14T00:00:${String(i % 60).padStart(2, "0")}Z`, "handoff_prepared"));
    expect(list).toHaveLength(AUDIT_CAP);
    const newest = ev("2026-12-01T00:00:00Z", "decision_added");
    expect(appendEvent(list, newest)[0]).toEqual(newest);
  });
  it("keeps only action, person, time and reference", () => {
    expect(Object.keys(ev("2026-11-14T00:00:00Z", "readback_refused")).sort()).toEqual(["action", "at", "ref", "who"]);
  });
});

describe("monthCounts", () => {
  it("counts per month, newest month first", () => {
    const rows = monthCounts([
      ev("2026-12-02T00:00:00Z", "handoff_prepared"),
      ev("2026-12-01T00:00:00Z", "readback_refused"),
      ev("2026-11-20T00:00:00Z", "handoff_prepared"),
      ev("2026-11-19T00:00:00Z", "handoff_acknowledged"),
      ev("2026-11-18T00:00:00Z", "decision_added"),
      ev("2026-11-18T00:00:00Z", "decision_confirmed"),
      ev("2026-11-17T00:00:00Z", "samples_loaded"),
    ]);
    expect(rows).toEqual([
      { month: "2026-12", prepared: 1, acknowledged: 0, refused: 1, decisions: 0 },
      { month: "2026-11", prepared: 1, acknowledged: 1, refused: 0, decisions: 2 },
    ]);
  });
});

describe("lastGateRefusal", () => {
  const refused = (at: string, ref = "OPS-1"): AuditEvent => ({ at, who: "", action: "gate_refused", ref });
  const trail = [ev("2026-12-15T12:00:00Z", "handoff_acknowledged"), refused("2026-12-15T11:00:00Z"), refused("2026-12-15T10:30:00Z", "OPS-2"), refused("2026-12-14T09:00:00Z")];
  it("gives the newest refusal of this work item", () => {
    expect(lastGateRefusal(trail, "OPS-1", null)).toBe("2026-12-15T11:00:00Z");
    expect(lastGateRefusal(trail, "OPS-2", null)).toBe("2026-12-15T10:30:00Z");
  });
  it("ignores refusals from before the handoff was prepared, and other actions", () => {
    expect(lastGateRefusal(trail, "OPS-1", "2026-12-15T11:30:00Z")).toBeNull();
    expect(lastGateRefusal([ev("2026-12-15T12:00:00Z", "handoff_prepared")], "OPS-1", null)).toBeNull();
  });
});
