"use client";

export default function ScheduleError({ retry }: { error: unknown; retry: () => void }) {
  return (
    <div className="alert alert-warning">
      <p className="mb-2">We could not load the schedule. Please try again later.</p>
      <button type="button" className="btn btn-sm btn-outline-secondary" onClick={() => retry()}>
        Try again
      </button>
    </div>
  );
}
