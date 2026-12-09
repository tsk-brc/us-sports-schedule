// 日付だけの文字列（2026-12-13）はUTCの0時として読まれるので、UTCのまま書式化する。
// サーバーのタイムゾーンで書式化すると、アメリカでは前日になる
function parseDay(date: string): Date {
  return new Date(`${date}T00:00:00Z`);
}

export function formatDay(date: string): string {
  return new Intl.DateTimeFormat("en-US", {
    weekday: "long",
    month: "long",
    day: "numeric",
    year: "numeric",
    timeZone: "UTC",
  }).format(parseDay(date));
}

export function formatShortDate(date: string, { withYear = false } = {}): string {
  return new Intl.DateTimeFormat("en-US", {
    month: "short",
    day: "numeric",
    ...(withYear ? { year: "numeric" } : {}),
    timeZone: "UTC",
  }).format(parseDay(date));
}

// Node.jsのICUの版によって、AMの前の空白が通常の空白とナローノーブレークスペースで変わるので、部品から組み立てる
export function formatUpdatedAt(timestamp: string): string {
  const parts = Object.fromEntries(
    new Intl.DateTimeFormat("en-US", {
      month: "short",
      day: "numeric",
      year: "numeric",
      hour: "numeric",
      minute: "2-digit",
      timeZone: "America/New_York",
    })
      .formatToParts(new Date(timestamp))
      .map((part) => [part.type, part.value]),
  );
  return `${parts.month} ${parts.day}, ${parts.year} ${parts.hour}:${parts.minute} ${parts.dayPeriod} ET`;
}
