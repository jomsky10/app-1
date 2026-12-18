# app-1

Static ServerOS release simulation served by digest-pinned nginx on port 80.
The homepage displays the release from `VERSION` and the Git commit revision;
`/version.txt` exposes both as plain text.

## Operator release process

1. Review the source and workflows, then commit and push when authorized.
2. Pull requests run build and smoke tests on GitHub-hosted Ubuntu runners.
   Pushes to `main` automatically run **Build, test and publish staging**;
   manual dispatch on `main` also works. The workflow publishes the tested
   image to `ghcr.io/jomsky10/app-1:sha-<commit>` and `:staging`, calls the
   native ServerOS staging hook, and polls the public HTTPS version endpoint.
3. Record the staging digest from the workflow summary. Confirm the served
   homepage and running image digest with infrastructure. Do not promote an
   unverified candidate. A successful hook response means deployment started;
   the workflow also requires the expected version and full revision to be served.
4. Dispatch **Promote verified staging digest** on `main` with that exact
   `sha256:...` digest. The workflow checks that staging still points to it,
   retags the existing manifest as `:production` and checks digest equality.
   It does not rebuild the image.
5. Coordinate production deployment and verify the same release and digest.

Both workflows use GitHub-hosted runners; there is no local build step.
GHCR publishing uses the repository's built-in `GITHUB_TOKEN`. Ensure the
repository has package write access and infrastructure has package pull access.
The staging workflow requires the repository secret `STAGING_DEPLOY_HOOK`.
It expects HTTP 202 and a JSON response confirming the staging application and
deployment job. It never follows redirects or retries the hook POST, and never
prints the hook URL or response body. Publication and verification share the
release concurrency group with manual production promotion. GitHub may replace
an older pending run with a newer pending run. Production deployment remains
manual. The image targets Linux amd64 (the standard Ubuntu runner architecture).
