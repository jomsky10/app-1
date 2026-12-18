# ServerOS release simulation — issue log

Record each observed issue, its resolution, verification status and any
outstanding operator action here. Never include credentials or hook URLs.

## 2026-12-18 — Initial release 1.0.0

| Issue | Resolution | Status |
| --- | --- | --- |
| Git commit failed: author identity unknown | Configured repository-local name and email from the existing commit author. | Resolved; commit `1f7a29d` created. |
| HTTPS push failed: no GitHub credentials available | Used a temporary personal access token through the private secret prompt, with repository contents and workflows write access. No token persisted in Git configuration. | Resolved; `1f7a29d` pushed to `main`. |
| GitHub Actions warned that `actions/checkout@v4` targets deprecated Node.js 20 | Updated checkout to `v6`, whose action metadata specifies Node.js 24. | Local fix; pending commit, push and fresh runner validation. |
| Staging smoke test failed with curl exit 56, connection reset by peer | Likely NGINX startup race; original retry handled connection refusals but not resets. Added bounded retries for all errors and container log output before cleanup. | Local fix; underlying cause and fix effectiveness pending fresh runner validation. |

The reported runner log shows a container was started and the first HTTP
request failed. The failed run did not reach GHCR publishing. YAML parsing,
Bash syntax validation and Git diff checks passed for the local workflow fixes.
No local image builds were performed.

## Outstanding release verification

- Commit and push fixes after operator approval, then dispatch a new staging
  workflow from `main` (rerunning the old run uses its original revision).
- Confirm smoke tests pass and record the published staging digest.
- If smoke tests still fail, inspect the newly captured NGINX logs.
- Verify the deployed staging homepage, `/version.txt`, and running image
  digest before manually promoting that exact digest to `:production`.
- Native secret deployment hooks remain deferred; coordinate with DevOPS.

Release contract: `ghcr.io/jomsky10/app-1`, tags `:staging`, `:production`,
and `:sha-<commit>`, HTTP port 80, Linux amd64 on GitHub-hosted runners.
Production promotion retags the verified staging manifest without rebuilding.
