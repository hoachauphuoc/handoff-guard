/// <reference types="vite/client" />
import { describe, expect, it } from "vitest";
import manifest from "../manifest.yml?raw";
import readme from "../README.md?raw";

const list = (re: RegExp, text: string) => [...text.matchAll(re)].map((m) => m[1]).sort();

describe("scopes", () => {
  const scopes = manifest.slice(manifest.indexOf("  scopes:"));
  const manifestScopes = list(/^ {4}- (\S+)\s*$/gm, scopes);
  const tableScopes = list(/^\| `([^`]+)` \|/gm, readme);

  it("are exactly the scopes in the README table", () => {
    expect(manifestScopes.length).toBeGreaterThan(0);
    expect(tableScopes).toEqual(manifestScopes);
  });

  it("have no external egress", () => {
    expect(manifest).not.toMatch(/external:/);
  });

  it("state the honesty lines", () => {
    expect(readme).toContain("synthetic");
    expect(readme).toContain("written by a model");
    expect(readme).toContain("agreement with Muse labels");
  });
});

describe("app.rovo metadata", () => {
  // Atlassian requires it from 5 January 2027 for apps with rovo:skill or rovo:mcp modules.
  const app = manifest.slice(manifest.indexOf("\napp:"));
  const field = (name: string) => app.match(new RegExp(`^ {4}${name}: (.+)$`, "m"))?.[1] ?? "";

  it("is present with Atlassian's limits", () => {
    expect(app).toMatch(/^ {2}rovo:$/m);
    expect(field("tag").length).toBeGreaterThan(0);
    expect(field("tag").length).toBeLessThanOrEqual(8);
    expect(field("description").length).toBeGreaterThan(0);
    expect(field("description").length).toBeLessThanOrEqual(100);
    const keywords = field("keywords").replace(/^\[|\]$/g, "").split(",").map((k) => k.trim()).filter(Boolean);
    expect(keywords.length).toBeGreaterThan(0);
    expect(keywords.join("").length).toBeLessThanOrEqual(50);
  });
});
