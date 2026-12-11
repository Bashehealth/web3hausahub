import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Web3Hausa Scheduler",
  description: "Schedule and manage publishing across your social channels.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
