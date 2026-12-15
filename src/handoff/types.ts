import type { Advisory } from "../rules/advisories";
import type { Explanation } from "./explain";
import type { Fingerprint } from "./drift";
import type { Action } from "./ipass";
import type { Proposal } from "../decisions/types";
import type { Finding, HandoffResult } from "../rules/types";
import type { Slot } from "./receipt";

/** A prepared handoff, stored per work item. Sender and receiver are Atlassian account ids. */
export type HandoffRecord = {
  fromId: string;
  toId: string;
  acknowledged: string[];
  preparedAt: string;
  /** Decision id -> ISO time the receiver acknowledged it. */
  acknowledgedAt: Record<string, string>;
  /** How the record came about. Absent on records saved before reassignment detection: those were manual. */
  origin?: "manual" | "reassignment";
  /** What the work item looked like when each decision was acknowledged. Absent on older acknowledgements. */
  acknowledgedWith?: Record<string, Fingerprint>;
  /** 1 on a record prepared under the I-PASS design: one read-back acknowledges every binding decision. Absent on older records. */
  protocol?: 1;
  /** Written by the sender: what could go wrong and what to do then. At most 300 characters. */
  contingency?: string;
  /** Written by the receiver when acknowledging under protocol 1; replaced each time. At most 600 characters. */
  readBack?: string;
  /** Typed answers the receiver gave instead of a read-back: a date or "yes" per slot. Replaced each time. */
  receipt?: Record<string, string>;
  /** Counts saves of this record, so a save made from an older copy is refused. Set by the store only. */
  rev?: number;
};

export type ValidatorResponse = { result: boolean; errorMessage?: string };

export type PanelState = {
  issueKey: string;
  record: HandoffRecord | null;
  result: HandoffResult | null;
  viewerId: string | null;
  isReceiver: boolean;
  /** The validator's extra refusal: the item is held by someone who is neither sender nor receiver. Shown so a Clear panel never meets a closed gate unexplained. */
  gateHeld: boolean;
  /** When the workflow gate last refused a transition of this work item, since the handoff was prepared; null when it has not. */
  gateRefusedAt: string | null;
  /** A read-back that the check accepts, built from the decisions that bind this item; empty when none bind. For the practice box. */
  exampleReadBack: string;
  /** Stored decisions for this project that are in force. With none, and no samples, the panel offers the samples. */
  inForceCount: number;
  /** The typed answers a receipt needs for this work item, one per constraint of each binding decision. */
  slots: Slot[];
  /** Typed answers Rovo drafted for the receiver, not signed; null when there is none. Shown to the receiver only. */
  draftReceipt: Record<string, string> | null;
  /** Whether this project still holds the demo decisions that Load sample decisions adds. */
  hasSamples: boolean;
  /** Whether the viewer may prepare this handoff (again): the sender, the assignee or a project administrator once one exists. */
  canPrepare: boolean;
  /** Whether the viewer is an administrator of the project, so may confirm, add and retire decisions and load samples. */
  canManage: boolean;
  /** Stored decisions that reach this work item's project, in force or not. */
  decisionCount: number;
  /** Findings about the work item itself from a made-up handoff. Deliberately not a verdict. */
  practiceFindings: Finding[];
  /** Unconfirmed decisions found by Rovo for this work item. They bind nothing. */
  proposals: Proposal[];
  /** Plain-text edits that would stop the item contradicting its binding decisions. Advice only. */
  fixes: string[];
  /** Facts beside the verdict, never inside it. */
  advisories: Advisory[];
  /** Open work items of the project each proposal would contradict; null when they could not be counted. */
  /** Per proposal: the confirmed decisions it would make redundant or answer differently that the viewer may retire while confirming. */
  supersedes: Record<string, { id: string; title: string }[]>;
  /** Per proposal: the same kind of decisions that only their confirmer may supersede, so confirming leaves them in force. */
  supersedeBlocked: Record<string, { id: string; title: string }[]>;
  /** Per proposal: decisions in force that say the opposite for the same work. With any, plain Confirm is refused. */
  clash: Record<string, { id: string; title: string }[]>;
  /** Decision ids whose acknowledgement went stale because a field the decision reads changed. */
  stale: string[];
  /** Per acknowledged decision: everything that changed on the work item since it was acknowledged. */
  drift: Record<string, string[]>;
  /** Acknowledged decisions with no stored baseline, so changes since then cannot be told. */
  untracked: string[];
  /** The I-PASS name for the verdict, and one action per finding with its owner. Both are read from the rule check. */
  severity: string | null;
  actions: Action[];
  /** The sender's contingency, and the advice when it is not written as if-then. */
  contingency: { text: string; advisory: string | null } | null;
  proposalImpact: Record<string, { count: number; capped: boolean }> | null;
};

/** A refused read-back is an answer, not a failure: the reasons come back as data and nothing is stored. */
export type AcknowledgeAllReply =
  | { state: PanelState; reasons?: never; explanation?: never }
  | { state?: never; reasons: string[]; explanation?: Explanation };

/**
 * Whether a practice read-back would be refused or accepted. Nothing is stored. When it is accepted, `wouldBe` is
 * the rule check of the same work item handed to a stand-in second person who sent that read-back: one account
 * cannot be its own receiver, so this is the only way it sees what a Clear handoff looks like.
 */
export type PracticeReadBackReply = { accepted: boolean; reasons: string[]; explanation?: Explanation; wouldBe?: HandoffResult };
