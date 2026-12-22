import { ImageResponse } from "next/og";

export const size = { width: 1200, height: 630 };
export const contentType = "image/png";
export const alt = "Solace — a companion between therapy sessions";

export default function OpengraphImage() {
  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          justifyContent: "space-between",
          background: "#04050c",
          color: "#eef0f6",
          padding: 72,
        }}
      >
        <div style={{ fontSize: 34, letterSpacing: 2 }}>SOLACE</div>
        <div style={{ display: "flex", flexDirection: "column", gap: 18 }}>
          <div style={{ fontSize: 68, fontWeight: 600, lineHeight: 1.1 }}>
            For the days that matter.
          </div>
          <div style={{ fontSize: 30, color: "#b9becf" }}>
            Your therapist works with you once a week. We work with you every day.
          </div>
        </div>
        <div style={{ fontSize: 22, color: "#e0a48d" }}>
          A companion, not a crisis service.
        </div>
      </div>
    ),
    size,
  );
}
