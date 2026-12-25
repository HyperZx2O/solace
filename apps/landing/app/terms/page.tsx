import type { Metadata } from "next";

export const metadata: Metadata = { title: "Terms" };

export default function TermsPage() {
  return (
    <main style={{ maxWidth: "42rem", margin: "0 auto", padding: "4rem 1.5rem", lineHeight: 1.7 }}>
      <h1>Terms of use</h1>
      <p><em>Draft — legal review required before publication.</em></p>
      <h2>What Solace is</h2>
      <p>A companion for the days between therapy appointments. It is not therapy, not a diagnosis, not a treatment, and not a crisis service.</p>
      <h2>Who may use it</h2>
      <p>Adults 18 and over. If you are in immediate danger, call your local emergency number. In Bangladesh: 999, or Kaan Pete Roi at +880 9612-119911 (3:00 PM–3:00 AM daily).</p>
      <h2>Your data</h2>
      <p>You choose what to share with a connected therapist. Crisis detection and automatic escalation are required consents during onboarding and stay on until withdrawn through the two-step process in Settings. Crisis numbers and grounding tools never depend on an account, network, or consent.</p>
      <h2>Clinical limits</h2>
      <p>The app does not decide treatment. Results are provisional and contain no scores or severity labels. Instrument wording and routing thresholds require clinical sign-off before release.</p>
      <h2>Availability</h2>
      <p>Solace is provided &ldquo;as is&rdquo;. Crisis tools and grounding work offline. Other features need a network connection.</p>
    </main>
  );
}
