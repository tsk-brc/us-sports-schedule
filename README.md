# US Sports Schedule

アメリカのプロスポーツとNCAAの試合スケジュールを、州ごとに検索できるアプリです。画面は英語です。

## 対象

| 区分 | リーグ・競技 |
|---|---|
| プロ | NFL、MLB、NBA、NHL、MLS、WNBA、NWSL |
| NCAA（Division I） | Football（FBS・FCS）、Basketball（男子・女子） |

ほかのリーグ・競技やNCAAのDivision II・IIIは、まだ対応していません。issueで管理しています。

## 構成

- **画面**（`frontend`）：Next.js 16（App Router）+ TypeScript + Bootstrap 5。RailsのAPIはサーバー側から呼ぶので、ブラウザからRailsへは直接アクセスしません
- **API**（`web`）：Ruby on Rails 8.1（APIモード）+ PostgreSQL。州の一覧（`GET /api/states`）と州ごとの試合（`GET /api/states/:code`）をJSONで返します
- **定期取り込み**（`jobs`）：Solid Queueの定期実行（`config/recurring.yml`）
  - 毎時：前日から2日先まで（時刻の変更・延期・結果を反映する）
  - 毎日4時（東部時間）：前日から60日先まで

## 取得元

ESPNの非公式API（`site.api.espn.com`のscoreboard）から取得しています。公式に提供されているAPIではないため、予告なく仕様が変わったり、使えなくなったりすることがあります。

- 1日ずつ取得します（日付の範囲を指定すると400になる）
- リクエストの間隔を0.5秒あけています（`SyncSchedulesJob.request_interval`）

## 州の決め方

州の画面には、次の2つを合わせて表示します。画面の切り替えで片方だけにもできます（ニューヨーク州の例）。

- **Played in New York**：その州の会場で開催される試合（中立地の試合も含む）
- **New York teams**：その州のチームの試合（アウェイも含む）

チームの州は、中立地でないホームゲームの会場で一番多い州にしています。そのため、GiantsとJetsはニュージャージー州のチームになります。チーム名の地名が別の州を指すチームは、名前の州でも検索に出します（`Team::ADDITIONAL_STATES`）。

| チーム | 本拠地 | 名前の州でも出す |
|---|---|---|
| New York Giants・New York Jets（NFL） | NJ | NY |
| Washington Commanders（NFL） | MD | DC |
| Red Bull New York（MLS）・Gotham FC（NWSL） | NJ | NY |

- 取り込んだ期間にホームゲームがないチームは州が決まらず、そのチームのアウェイの試合は州の画面に出ません。初回は過去にさかのぼって取り込んでください（セットアップを参照）
- ワシントンD.C.は、州と同じく検索できます
- カナダのチームはどの州にも属さず、米国のチームの対戦相手としてだけ表示されます
- 海外開催の試合（NFLのロンドン開催など）は、会場の州の画面には出ず、チームの州の画面にだけ出ます
- 試合の時刻は会場の現地時刻で表示します。時刻が未定の試合は「TBD」と表示します

## セットアップ

Docker・Docker Composeが必要です。

```bash
docker compose up -d db web frontend
# 初回のデータ取り込み。チームの州はホームゲームの会場から決まるので、今シーズンの開幕ごろまでさかのぼって取り込む。
# リクエストの間隔をあけているので、数十分かかる
docker compose exec web bin/rails schedules:sync DAYS_BACK=120
# 定期取り込みを始める
docker compose up -d jobs
```

`schedules:sync`はキューを通さずに動くので、定期取り込みと同時に動くと、同じ試合を作ろうとして失敗することがあります。`jobs`が動いているときに手で取り込む場合は、先に`docker compose stop jobs`で止めてください。

- 画面：http://localhost:6004
- API：http://localhost:6003/api/states
- 取り込む日数は`DAYS_BACK`・`DAYS_AHEAD`で変えられます（例：`bin/rails schedules:sync DAYS_AHEAD=14`）
- `jobs`のコンテナが動いている間は、定期取り込みが自動で動きます
- `frontend`のnode_modulesはコンテナの中に別に持っています。`package.json`が変わったら`docker compose up -d --build -V frontend`で入れ直してください

## テスト・チェック

```bash
# Rails
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec
bundle exec rubocop
bin/brakeman --no-pager

# 画面
cd frontend
npm run lint
npm run typecheck
npm test
```

GitHub Actionsでも、PRとmainへのpushで、RuboCop・Brakeman・bundler-audit・RSpecと、画面のlint・型チェック・テスト・ビルドを実行します。

画面は州の一覧をRailsとは別に持っています（ビルド時に州ごとのページを作るため）。州を変えるときは`app/models/us_state.rb`と`frontend/src/lib/states.ts`の両方を直してください。両者が一致しないと画面のテストが失敗します。
