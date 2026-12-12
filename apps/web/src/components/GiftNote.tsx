"use client";

import { useState } from "react";

/**
 * The plan button while paying isn't open yet but the launch gift is on (owner, 2026-12-12): clicking it says that signing up
 * until 30 Azar gives free Gold, instead of a dead button.
 */
export function GiftNote({ label, message, className }: { label: string; message: string; className: string }) {
  const [shown, setShown] = useState(false);
  return (
    <>
      <button type="button" onClick={() => setShown(true)} aria-expanded={shown} className={className}>{label}</button>
      {shown && <p role="status" className="mt-2 rounded-lg bg-gold/15 px-3 py-2 text-center text-xs font-bold text-gold-dark">{message}</p>}
    </>
  );
}
