import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Market POS — Owner Dashboard",
  description: "Read-only owner view of market data",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
