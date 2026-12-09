import type { Game, GameSide, GameStatus } from "@/lib/types";

const STATUS_BADGES: Partial<Record<GameStatus, { label: string; className: string }>> = {
  in_progress: { label: "Live", className: "text-bg-danger" },
  final: { label: "Final", className: "text-bg-secondary" },
  postponed: { label: "Postponed", className: "text-bg-warning" },
  canceled: { label: "Canceled", className: "text-bg-warning" },
  suspended: { label: "Suspended", className: "text-bg-warning" },
};

function Side({ side }: { side: GameSide }) {
  return (
    <span className={side.in_state ? "fw-bold" : undefined}>
      {side.name}
      {side.score != null && <span className="ms-1 fw-semibold">{side.score}</span>}
    </span>
  );
}

export function GameRow({ game }: { game: Game }) {
  const badge = STATUS_BADGES[game.status];
  return (
    <li className="list-group-item d-flex gap-3 align-items-start">
      <div className="game-time text-nowrap fw-semibold">{game.time_label}</div>
      <div className="flex-grow-1">
        <div className="mb-1 d-flex gap-1">
          <span className="badge text-bg-dark">{game.league_short_name}</span>
          {game.season_type_label && <span className="badge text-bg-secondary">{game.season_type_label}</span>}
          {game.neutral_site && <span className="badge text-bg-light border">Neutral site</span>}
        </div>
        <div>
          <Side side={game.away} />
          <span className="text-body-secondary mx-1">{game.neutral_site ? "vs" : "@"}</span>
          <Side side={game.home} />
        </div>
        {game.venue && (
          <div className="small text-body-secondary">
            {game.venue.name} · {game.venue.location}
          </div>
        )}
      </div>
      {badge && (
        <div className="text-nowrap">
          <span
            className={`badge ${badge.className}`}
            title={game.status === "in_progress" ? (game.status_detail ?? undefined) : undefined}
          >
            {badge.label}
          </span>
        </div>
      )}
    </li>
  );
}
