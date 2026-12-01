# Gitea Actions

CI runs on branch pushes and pull requests, checking formatting, modules, race
tests, vet, the GoReleaser configuration, and the client build. New CI runs
cancel earlier runs for the same branch or pull request; this requires Gitea
1.26 or later.

Enable repository Actions and provide a `debian-13` runner that can download the
pinned GitHub actions and the Go version specified in go.mod. The runner needs
a C compiler for race tests. A pushed `v*` tag runs validation and publishes a
Gitea release with Linux, macOS, and Windows archives for amd64 and arm64,
plus checksums. Use a semantic version tag such as `v1.2.0`.

The release job uses the built-in `GITEA_TOKEN`; its effective permissions must
allow writing releases. Gitea must permit `.tar.gz` and `.txt` release
attachments for the archives and checksums. The release uses the Gitea server
and API URLs supplied by Actions; no registry credentials are needed.

GitHub Dependabot's configuration is GitHub-specific. Gitea dependency update
pull requests require a separately configured service such as Renovate.
