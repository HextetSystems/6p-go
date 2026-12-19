# Gitea Actions

Gitea (`6paster/6p-go`) is authoritative for source, CI, releases, and
Renovate. GitHub (`HextetSystems/6p-go`) is a passive source mirror and release
distribution endpoint. GitHub Actions and Dependabot configuration are not
maintained here.

## CI and release

Protect `main` in Gitea and require the Gitea CI check before merging. Restrict
creation of release tags to authorized maintainers. CI runs formatting and
module checks, build, race tests, vet, pinned govulncheck, the GitHub release
publication regression suite, and GoReleaser configuration validation.

A pushed `v*` tag runs GoReleaser once. It publishes six `tar.gz` archives
named `6p-go_VERSION_OS_ARCH.tar.gz` for Linux, macOS, and Windows on amd64 and
arm64, plus SHA-256 `checksums.txt`, to Gitea. A dependent job downloads these
published assets, checks their hashes, creates a GitHub draft release, uploads
the same assets, verifies the uploaded names and hashes, then publishes it.
It never rebuilds release binaries. Windows ZIP archives are not produced.

Before pushing the first release tag, verify GitHub Actions is disabled or the
mirror has received the commit that removes `.github/workflows` so its legacy
release workflow cannot publish a duplicate. Wait for the GitHub source and tag
mirror to reach the intended commit before relying on publication parity.

## Operator acceptance

- **Gitea branch protection:** protect `main`, require CI, and restrict who may
  update release tags.
- **Renovate:** confirm organization autodiscovery includes `6paster/6p-go` and
  the bot can read the repository and open branches and pull requests. No
  Renovate credentials or service configuration belong in this repository.
- **Gitea release permissions:** enable Actions, provide a `debian-13` runner,
  and ensure the built-in `GITEA_TOKEN` can create releases and upload `.tar.gz`
  and `.txt` attachments.
- **GitHub release credentials:** configure `GH_RELEASE_TOKEN` as a Gitea
  Actions secret, with `Contents: write` on `HextetSystems/6p-go`.
- **Source and tag mirroring:** verify Gitea's existing mirror credential and
  configuration cover branches and tags. This credential is separate from
  `GITEA_TOKEN` and `GH_RELEASE_TOKEN`.
- **GitHub Actions retirement:** before the first release tag is pushed, verify
  the legacy GitHub release workflow is disabled or removed on the mirror. Keep
  the workflow deletion in the source change and confirm the mirror received it
  before tagging.

GitHub release publication uses `GH_RELEASE_TOKEN`; it does not use GitHub
Actions `GITHUB_TOKEN`. No container or registry credentials are required.
