import Link from "next/link";

export default function NotFound() {
  return (
    <div>
      <h1 className="h2">Page not found</h1>
      <p>
        <Link href="/">Choose a state</Link> to see its games.
      </p>
    </div>
  );
}
