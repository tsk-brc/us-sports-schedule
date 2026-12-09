import { redirect } from "next/navigation";
import type { NextRequest } from "next/server";
import { findState } from "@/lib/states";

// JavaScriptなしでも州を選べるよう、トップのフォームの送信先をここにしてリダイレクトする
export function GET(request: NextRequest) {
  const state = findState(request.nextUrl.searchParams.get("state"));
  redirect(state ? `/states/${state.code.toLowerCase()}` : "/");
}
