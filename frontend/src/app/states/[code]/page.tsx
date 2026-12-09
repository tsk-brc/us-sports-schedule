import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { STATES, findState } from "@/lib/states";
import { StateSchedule } from "./state-schedule";

// 存在しない州を404で返すため、Suspenseの外でparamsを読む。その代わり、この画面へのクライアント遷移は州が決まるまで待つ
export const instant = false;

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

export default async function StatePage({ params, searchParams }: PageProps<"/states/[code]">) {
  const state = findState((await params).code);
  // Suspenseの外で呼ぶ。中で呼ぶと、ストリーミングが始まった後なので404ではなく200になる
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
