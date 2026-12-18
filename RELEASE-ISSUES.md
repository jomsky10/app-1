# ServerOS release simulation — issue log

Record each observed issue, its resolution, verification status and any
outstanding operator action here. Never include credentials or hook URLs.

## 2026-12-18 — Initial release 1.0.0

| Issue | Resolution | Status |
| --- | --- | --- |
| Git commit failed: author identity unknown | Configured repository-local name and email from the existing commit author. | Resolved; commit `1f7a29d` created. |
| HTTPS push failed: no GitHub credentials available | Used a temporary personal access token through the private secret prompt, with repository contents and workflows write access. No token persisted in Git configuration. | Resolved; `1f7a29d` pushed to `main`. |
| GitHub Actions warned that `actions/checkout@v4` targets deprecated Node.js 20 | Updated checkout to `v6`, whose action metadata specifies Node.js 24. | Resolved; operator confirmed fresh run passed on `ed32fe7`. |
| Staging smoke test failed with curl exit 56, connection reset by peer | Likely NGINX startup race; original retry handled connection refusals but not resets. Added bounded retries for all errors and container log output before cleanup. | Resolved in fresh run on `ed32fe7`, per operator; root cause remains inferred. |
| Push of `ed32fe7` failed with invalid credentials | Reauthenticated with a replacement token through the private secret prompt. | Resolved; commit pushed to `main`. |

The reported runner log shows a container was started and the first HTTP
request failed. The failed run did not reach GHCR publishing. YAML parsing,
Bash syntax validation and Git diff checks passed for the local workflow fixes.
No local image builds were performed.

## Outstanding release verification

- Operator confirmed the fresh staging workflow completed without errors.
- Record the published staging digest from the workflow summary.
- If smoke tests still fail, inspect the newly captured NGINX logs.
- Verify the deployed staging homepage, `/version.txt`, and running image
  digest before manually promoting that exact digest to `:production`.
- Native secret deployment hooks remain deferred; coordinate with DevOPS.

Release contract: `ghcr.io/jomsky10/app-1`, tags `:staging`, `:production`,
and `:sha-<commit>`, HTTP port 80, Linux amd64 on GitHub-hosted runners.
Production promotion retags the verified staging manifest without rebuilding.

## 1.0.1 — Native staging deployment

- Commit `9b5780e` enabled automatic staging publication, native hook POST and
  exact HTTPS version verification on pushes to main.
- [Run 50240341106](https://github.com/jomsky10/app-1/actions/runs/50240341106)
  failed the verification gate after 30 attempts. HTTP 200 did not imply the
  expected release was deployed. The endpoint independently returned 1.0.0,
  revision `ed32fe70021d006b0ed6717486f2f0e20f944d95`, with Cloudflare cache
  status DYNAMIC. Expected 1.0.1, revision
  `9b5780e98fe47383ac6ab63e36dc4d268dde7ff5`.
- DevOPS confirmed native hook job `149bd72b-39c1-4643-94de-1fe2636d095e`
  succeeded and pulled a newer image. New container `6950ef1474dd` on port
  21804 serves the expected 1.0.1 revision; old container `21f8286aa97d` on
  port 27436 still serves public traffic. Registry digest observed by DevOPS:
  `sha256:1539f63ac625f1e582adcaba17ff0f3cd6f6d785912922cb9bc2ee253237eaca`.
- Confirmed root cause: panel infrastructure occupies ports 80 and 443;
  ServerOS could not switch its application reverse proxy, and the Cloudflare
  tunnel still targets the old dynamically allocated backend port. DevOPS
  recommends investigating a stable managed proxy endpoint rather than manual
  tunnel changes for every release. Keep CI verification unchanged.
- Public HTTPS verification subsequently passed: an independent cache-busted
  request returned 1.0.1 and the full expected revision. Operator also confirmed
  the visible 1.0.1 feature on staging. The original workflow
  remains failed. Infrastructure routing fix details and repeatability remain
  to be confirmed; compare the running digest with the GitHub publication
  summary before promotion.
