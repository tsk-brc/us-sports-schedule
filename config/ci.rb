# Run using bin/ci

CI.run do
  step 'Setup', 'bin/setup --skip-server'

  step 'Style: Ruby', 'bin/rubocop'

  step 'Security: Gem audit', 'bin/bundler-audit'
  step 'Security: Brakeman code analysis', 'bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error'

  step 'Tests: Prepare database', 'bin/rails db:test:prepare'
  step 'Tests: RSpec', 'bundle exec rspec'

  step 'Frontend: Install', 'npm ci --prefix frontend'
  step 'Frontend: Lint', 'npm run lint --prefix frontend'
  step 'Frontend: Type check', 'npm run typecheck --prefix frontend'
  step 'Frontend: Tests', 'npm test --prefix frontend'

  # Optional: set a green GitHub commit status to unblock PR merge.
  # Requires the `gh` CLI and `gh extension install basecamp/gh-signoff`.
  # if success?
  #   step "Signoff: All systems go. Ready for merge and deploy.", "gh signoff"
  # else
  #   failure "Signoff: CI failed. Do not merge or deploy.", "Fix the issues and try again."
  # end
end
