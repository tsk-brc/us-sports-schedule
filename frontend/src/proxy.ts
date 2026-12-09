import { NextResponse, type NextRequest } from "next/server";
import { findState } from "@/lib/states";

// ページはHTMLの骨組みを先に送るので、ページの中でnotFound()を呼んでもHTTPの状態は200のままになる。
// 404を返すには、描画が始まる前のここで州を判定するしかない
export function proxy(request: NextRequest) {
  const code = request.nextUrl.pathname.split("/")[2];
  if (findState(code)) return NextResponse.next();
  // どのページにも当たらないパスに書き換えて、not-foundの画面を404で返す
  return NextResponse.rewrite(new URL("/_unknown-state", request.url));
}

export const config = {
  matcher: "/states/:code",
};
