import react from "@vitejs/plugin-react";
import tsconfigPaths from "vite-tsconfig-paths";
import { defineConfig } from "vitest/config";

export default defineConfig({
  plugins: [tsconfigPaths(), react()],
  test: {
    environment: "jsdom",
    // Testing Libraryが各テストの後に描画を片付けるのに、afterEachがグローバルにある必要がある
    globals: true,
    // サーバーのタイムゾーンが日付の表示に漏れないことを確かめるため、UTCより遅れたタイムゾーンで動かす
    env: { TZ: "America/Los_Angeles" },
  },
});
