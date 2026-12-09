import type { Schedule, SearchParams } from "./types";

// サーバー側からだけ呼ぶので、NEXT_PUBLIC_を付けずブラウザに出さない
const API_BASE_URL = process.env.API_BASE_URL ?? "http://localhost:6003";

const SINGLE_PARAMS = ["scope", "team", "from", "to"] as const;

// 画面のURLはleagues=nfl&leagues=nbaだが、Railsは配列をleagues[]で受け取る。
// leaguesのまま渡すと、Railsでは最後の1つしか残らない
export function buildScheduleUrl(code: string, searchParams: SearchParams, baseUrl = API_BASE_URL): URL {
  const url = new URL(`/api/states/${code.toLowerCase()}`, baseUrl);
  for (const key of SINGLE_PARAMS) {
    const value = searchParams[key];
    if (typeof value === "string" && value !== "") url.searchParams.set(key, value);
  }
  for (const league of [searchParams.leagues ?? []].flat()) {
    url.searchParams.append("leagues[]", league);
  }
  return url;
}

export async function fetchSchedule(code: string, searchParams: SearchParams): Promise<Schedule> {
  const response = await fetch(buildScheduleUrl(code, searchParams));
  if (!response.ok) throw new Error(`Failed to load the schedule of ${code}: HTTP ${response.status}`);
  return response.json();
}
