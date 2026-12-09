import Link from "next/link";
import { statesByName } from "@/lib/states";

export default function Home() {
  const states = statesByName();
  return (
    <>
      <div className="mb-4">
        <h1 className="h2">Find games by state</h1>
        <p className="lead mb-3">
          NFL, MLB, NBA, NHL, MLS, WNBA, NWSL, and NCAA Division I football and basketball. See the games played in a
          state and every game of its teams, home or away.
        </p>
        <form method="get" action="/states" className="row g-2 align-items-center">
          <div className="col-auto">
            <label htmlFor="state" className="visually-hidden">
              State
            </label>
            <select id="state" name="state" className="form-select" required defaultValue="">
              <option value="" disabled>
                Choose a state
              </option>
              {states.map((state) => (
                <option key={state.code} value={state.code}>
                  {state.name}
                </option>
              ))}
            </select>
          </div>
          <div className="col-auto">
            <button type="submit" className="btn btn-primary">
              Show games
            </button>
          </div>
        </form>
      </div>

      <div className="row row-cols-2 row-cols-md-3 row-cols-lg-4 g-2">
        {states.map((state) => (
          <div key={state.code} className="col">
            <Link href={`/states/${state.code.toLowerCase()}`} className="btn btn-outline-secondary w-100 text-start">
              {state.name}
            </Link>
          </div>
        ))}
      </div>
    </>
  );
}
