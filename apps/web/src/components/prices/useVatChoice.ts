import { useSyncExternalStore } from "react";

/**
 * The reader's «با ارزش افزوده» choice, kept in this browser so it stays on from page to page and visit to visit until
 * they switch it off (owner, 2026-12-26). The server always renders without VAT (the listed prices).
 */
const KEY = "af.vat";
const listeners = new Set<() => void>();
let memory = false; // used when the browser refuses storage (private mode, blocked cookies)

function read(): boolean {
  try {
    return window.localStorage.getItem(KEY) === "1";
  } catch {
    return memory;
  }
}

function subscribe(onChange: () => void) {
  listeners.add(onChange);
  window.addEventListener("storage", onChange); // another open tab
  return () => {
    listeners.delete(onChange);
    window.removeEventListener("storage", onChange);
  };
}

function write(on: boolean) {
  memory = on;
  try {
    window.localStorage.setItem(KEY, on ? "1" : "0");
  } catch {
    // the choice then lasts until the page is closed
  }
  listeners.forEach((l) => l());
}

export function useVatChoice(): [boolean, (on: boolean) => void] {
  return [useSyncExternalStore(subscribe, read, () => false), write];
}
