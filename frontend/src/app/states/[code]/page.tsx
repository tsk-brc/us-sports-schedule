import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { STATES, findState } from "@/lib/states";
import { StateSchedule } from "./state-schedule";

export function generateStaticParams() {
  return STATES.map((state) => ({ code: state.code.toLowerCase() }));
}

export async function generateMetadata({ params }: PageProps<"/states/[code]">): Promise<Metadata> {
  const state = findState((await params).code);
  if (!state) return {};
  return {
    title: `${state.name} sports schedule`,
    description: `NFL, MLB, NBA, NHL, MLS, WNBA, NWSL, and NCAA Division I games played in ${state.name} and every game of ${state.name} teams.`,
  };
}

export default function StatePage({ params, searchParams }: PageProps<"/states/[code]">) {
  return (
    <Suspense>
      <StateContent params={params} searchParams={searchParams} />
    </Suspense>
  );
}

async function StateContent({ params, searchParams }: PageProps<"/states/[code]">) {
  const state = findState((await params).code);
  // 存在しない州はProxyが404にするので、ここに来るのはProxyを通らなかったときだけ
  if (!state) notFound();

  return (
    <>
      <nav aria-label="breadcrumb">
        <ol className="breadcrumb">
          <li className="breadcrumb-item">
            <Link href="/">States</Link>
          </li>
          <li className="breadcrumb-item active" aria-current="page">
            {state.name}
          </li>
        </ol>
      </nav>
      <h1 className="h2 mb-3">{state.name}</h1>
      <Suspense fallback={<p className="text-body-secondary">Loading games…</p>}>
        <StateSchedule state={state} searchParams={searchParams} />
      </Suspense>
    </>
  );
}
