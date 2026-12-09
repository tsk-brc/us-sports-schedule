import type { Metadata } from "next";
import Link from "next/link";
import "bootstrap/dist/css/bootstrap.min.css";
import "./globals.css";

export const metadata: Metadata = {
  title: { default: "US Sports Schedule", template: "%s | US Sports Schedule" },
  description:
    "Find NFL, MLB, NBA, NHL, MLS, WNBA, NWSL, and NCAA Division I football and basketball games by state.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en">
      <body className="bg-body-tertiary">
        <nav className="navbar navbar-dark bg-dark">
          <div className="container">
            <Link href="/" className="navbar-brand fw-semibold">
              US Sports Schedule
            </Link>
            <span className="navbar-text small d-none d-md-inline">Pro &amp; NCAA Division I games by state</span>
          </div>
        </nav>
        <main className="container py-4">{children}</main>
        <footer className="container pb-4 small text-body-secondary">
          Schedule data from ESPN. Game times are shown in each venue&apos;s local time.
        </footer>
      </body>
    </html>
  );
}
