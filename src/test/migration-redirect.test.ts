import { readFileSync } from "node:fs";
import { runInNewContext } from "node:vm";
import { describe, expect, it, vi } from "vitest";

describe("migrated website redirect", () => {
  it.each(["/", "/auth", "/reset-password", "/?view=history"])(
    "redirects visitors from %s to the new homepage without retaining the old URL",
    (path) => {
      const html = readFileSync(`${process.cwd()}/index.html`, "utf8");
      const script = html.match(/<script>\s*([\s\S]*?)<\/script>/)?.[1];
      if (!script) throw new Error("Missing migration redirect");
      const replace = vi.fn();
      runInNewContext(script, {
        window: { location: { href: `https://buzakovasz.lovable.app${path}`, replace } },
      });
      expect(replace).toHaveBeenCalledExactlyOnceWith("https://buzakovasz.circooler.org/");
    },
  );
});