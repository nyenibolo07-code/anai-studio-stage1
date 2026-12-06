import type { Metadata } from "next";
import type { ReactNode } from "react";
import "./globals.css";
import { SmoothScrollProvider } from "@/components/smooth-scroll-provider";

export const metadata: Metadata = {
  title: "AnAI Studio — ruang kreatif berbantuan AI",
  description:
    "Ruang kerja kreatif untuk membantu proses editing foto dan video dengan AI.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: ReactNode;
}>) {
  return (
    <html lang="id">
      <body>
        <SmoothScrollProvider>{children}</SmoothScrollProvider>
      </body>
    </html>
  );
}
