/// <reference types="vite/client" />
import { describe, expect, it } from "vitest";
import readme from "../README.md?raw";

// The README's claims table points a reader at a code file and a test by name. A renamed test or a moved
// file would leave a claim nobody can check, so every pointer is read back from the repository.
const tests = import.meta.glob<string>("./*.test.ts", { query: "?raw", import: "default", eager: true });
const code = new Set(
  Object.keys(import.meta.glob(["../src/**/*.{ts,tsx}", "../scripts/*.ts", "../manifest.yml"], { query: "?raw", import: "default" })).map((k) => k.slice(3)),
);
const section = readme.slice(readme.indexOf("## Claims, and where to check them"), readme.indexOf("## Bounce autopsy and extra checks"));
const rows: string[] = section.split("\n").filter((l: string) => l.startsWith("| ") && !l.startsWith("| Claim"));

describe("README claims table", () => {
  it("has a row per claim", () => {
    expect(rows.length).toBeGreaterThanOrEqual(10);
  });

  for (const row of rows) {
    const [, claim = "", files = "", test = ""] = row.split("|");
    it(`points at files and tests that exist: ${claim.trim()}`, () => {
      for (const m of files.matchAll(/`([^`]+\.(?:ts|tsx|yml))`/g)) expect(code.has(m[1]!), m[1]).toBe(true);
      const testFile = /`tests\/([^`]+)`/.exec(test)?.[1];
      if (!testFile) return;
      const source = tests[`./${testFile}`];
      expect(source, testFile).toBeDefined();
      for (const m of test.matchAll(/"([^"]+)"/g)) expect(source, `${testFile}: ${m[1]}`).toContain(`"${m[1]}"`);
    });
  }
});
