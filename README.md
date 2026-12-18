# app-1

Static ServerOS release simulation served by digest-pinned nginx on port 80.
The homepage displays the release from `VERSION` and the Git commit revision;
`/version.txt` exposes both as plain text.

## Operator release process

1. Review the source and workflows, then commit and push when authorized.
2. Pull requests run build and smoke tests on GitHub-hosted Ubuntu runners.
   Dispatch **Build, test and publish staging** on `main` to publish the tested
   image to `ghcr.io/jomsky10/app-1:sha-<commit>` and `:staging`.
3. Record the staging digest from the workflow summary. Coordinate staging
   deployment with infrastructure and verify the served homepage, version,
   revision and running image digest. Do not promote an unverified candidate.
4. Dispatch **Promote verified staging digest** on `main` with that exact
   `sha256:...` digest. The workflow checks that staging still points to it,
   retags the existing manifest as `:production` and checks digest equality.
   It does not rebuild the image.
5. Coordinate production deployment and verify the same release and digest.

Both workflows use GitHub-hosted runners; there is no local build step.
GHCR publishing uses the repository's built-in `GITHUB_TOKEN`. Ensure the
repository has package write access and infrastructure has package pull access.
Native deployment hooks will be configured separately using GitHub secrets;
neither workflow invokes a deployment hook today. The initial image targets
Linux amd64 (the standard Ubuntu runner architecture).
