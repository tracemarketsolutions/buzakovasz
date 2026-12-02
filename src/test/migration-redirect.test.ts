import { describe, expect, it, vi } from "vitest";
import html from "../../index.html?raw";

describe("Migrated website", () => {
  it.each(["/", "/auth", "/reset-password", "/?view=history"])(
    "replaces the old %s address with the new website",
    (pathname) => {
      const redirect = html.match(/<script>\s*([\s\S]*?)<\/script>/)?.[1];
      if (!redirect) throw new Error("Missing migration redirect");
      const replace = vi.fn();
      const oldWindow = { location: { pathname, replace } };
      new Function("window", redirect)(oldWindow);
      expect(replace).toHaveBeenCalledExactlyOnceWith("https://buzakovasz.circooler.org/");
    },
  );
});