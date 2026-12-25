import type { Metadata } from "next";

export const metadata: Metadata = { title: "Privacy" };

export default function PrivacyPage() {
  return (
    <main style={{ maxWidth: "42rem", margin: "0 auto", padding: "4rem 1.5rem", lineHeight: 1.7 }}>
      <h1>Privacy notice</h1>
      <p><em>Draft — legal review required before publication.</em></p>
      <h2>What we collect</h2>
      <p>Account email and password hash; age confirmation (18+), not date of birth; check-ins and task state; journal entries (encrypted at rest; AI scanning looks for crisis language only); safety-plan fields (encrypted; field 4 never shared); consent choices (append-only); survey answers and computed scores (never shown to you as numbers); device tokens for discreet notifications (push payloads carry no mental-health content).</p>
      <h2>What we do not collect</h2>
      <p>No analytics, trackers, cookies, crash-content uploads, advertising IDs, or third-party scripts on this site. The waitlist stores only the email you submit.</p>
      <h2>Who can see it</h2>
      <p>Only you, unless you connect a therapist. A therapist sees a patient only while an active connection exists, and only the data types consented to. No connection means no access.</p>
      <h2>Retention</h2>
      <p>Crisis history: 24 months. Consent records: indefinitely. Other data until account deletion (two-step, in Settings).</p>
      <h2>Contact</h2>
      <p>opensource@solace.app</p>
    </main>
  );
}
