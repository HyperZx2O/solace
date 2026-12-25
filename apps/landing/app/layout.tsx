import type { Metadata } from "next";
import { Fraunces, Noto_Sans_Bengali, Onest } from "next/font/google";
import type { ReactNode } from "react";
import { RegisterSW } from "@/components/register-sw";
import "./globals.css";
import "./flowstate.css";

const onest = Onest({
  subsets: ["latin"],
  weight: ["400", "500"],
  variable: "--font-onest",
  display: "swap",
});

const fraunces = Fraunces({
  subsets: ["latin"],
  weight: ["400", "500"],
  variable: "--font-serif",
  display: "swap",
});

const bengali = Noto_Sans_Bengali({
  subsets: ["bengali"],
  weight: ["400", "500"],
  variable: "--font-bn",
  display: "swap",
});

const siteUrl = process.env.NEXT_PUBLIC_SITE_URL ?? "https://solace.app";

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title: {
    default: "Solace — a companion between therapy sessions",
    template: "%s · Solace",
  },
  description: "Your therapist works with you once a week. We work with you every day.",
  applicationName: "Solace",
  robots: { index: true, follow: true },
  openGraph: {
    type: "website",
    url: siteUrl,
    siteName: "Solace",
    title: "Solace — a companion between therapy sessions",
    description: "Daily support for the days between therapy appointments. Not a crisis service.",
  },
  twitter: {
    card: "summary_large_image",
    title: "Solace — a companion between therapy sessions",
    description: "Daily support for the days between therapy appointments.",
  },
};

const jsonLd = {
  "@context": "https://schema.org",
  "@type": "SoftwareApplication",
  name: "Solace",
  applicationCategory: "HealthApplication",
  operatingSystem: "Android",
  description: "A trauma-recovery companion for the days between therapy sessions.",
  url: siteUrl,
  offers: { "@type": "Offer", price: "0", priceCurrency: "BDT" },
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en" className={`${onest.variable} ${fraunces.variable} ${bengali.variable}`} suppressHydrationWarning>
      <body>
        <script
          dangerouslySetInnerHTML={{
            __html: "document.documentElement.classList.add('js')",
          }}
        />
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
        />
        <RegisterSW />
        {children}
      </body>
    </html>
  );
}
