# Releasing

Publishing to [pub.dev](https://pub.dev/packages/jalali_birth_date_picker)
is automated with GitHub Actions. No pub.dev token or other long-lived secret
is stored in the repository: the publish job authenticates with short-lived
OpenID Connect (OIDC) tokens issued by GitHub.

## Workflows

| Workflow | File | Trigger | What it does |
| --- | --- | --- | --- |
| CI | `.github/workflows/ci.yml` | Push to `main`, pull requests, manual dispatch | Installs Flutter 3.44.7, runs `flutter analyze` and `flutter test`. |
| Publish to pub.dev | `.github/workflows/publish.yml` | Push of a `vX.Y.Z` tag | Runs analyze and tests (and checks that the tag matches the pubspec version), then publishes to pub.dev using the Dart team's reusable workflow. |

The analyze and test steps pin Flutter to 3.44.7. Newer Flutter releases
(3.47+) deprecate `package:flutter/material.dart` in favor of
`package:material_ui/material_ui.dart`, and those info-level diagnostics make
`flutter analyze` fail. Migrate the Material imports and raise the pinned
version when upgrading Flutter.

## One-time setup

1. Push the repository, including `.github/workflows/`, to GitHub and make sure
   GitHub Actions is enabled for the repository.
2. Open the package's admin page:
   <https://pub.dev/packages/jalali_birth_date_picker/admin>.
3. In the **Automated publishing** section, choose
   **Enable publishing from GitHub Actions** and enter:
   - **Repository:** `sam-dev1729/jalali_birth_date_picker`
   - **Tag pattern:** `v{{version}}`

That is enough for publishing. Optionally, harden it:

1. On the same pub.dev admin page, enable **Require GitHub Actions environment**
   and use the environment name `pub.dev`.
2. Create an environment named `pub.dev` in the GitHub repository settings
   (Settings → Environments) and add required reviewers if desired.
3. In `.github/workflows/publish.yml`, uncomment `environment: pub.dev` under
   the `publish` job's `with:` block.

Without the environment requirement, anyone who can push tags to the repository
can trigger a release. Tag protection rules in GitHub are another way to limit
that.

## Publishing a new version

1. Update `version` in `pubspec.yaml` (for example, `0.2.2`).
2. Add a matching entry at the top of `CHANGELOG.md` and update the install
   snippet in `README.md` when needed.
3. Commit the changes, push to `main`, and wait for the CI workflow to pass.
4. Create and push the tag that matches the pubspec version:

   ```bash
   git tag v0.2.2
   git push origin v0.2.2
   ```

   Creating a GitHub Release with that tag (for example `v0.2.2`) also works.
5. The **Publish to pub.dev** workflow starts from the tag push. It runs the
   tests, validates the package, and publishes the version to pub.dev.
   The screenshots under `screenshots/` are part of the package and are
   published with it.
6. Check the repository's **Actions** tab for the workflow run and the package's
   pub.dev audit log for the publication event.

The tag and the `version` in `pubspec.yaml` must be identical (the workflow
checks `v<version>`), and the tag pattern on pub.dev must match `v{{version}}`.

Pre-release versions such as `0.3.0-beta.1` need an extended tag filter in
`.github/workflows/publish.yml` (the current filter only matches `vX.Y.Z`).

When embedding images in `README.md`, use absolute URLs (for example a
`raw.githubusercontent.com` link). Pub.dev does not resolve relative image
paths from the package archive.

## Manual fallback

Manual publishing still works if Actions are unavailable. On a machine where
`PUB_HOSTED_URL` points at a mirror, pass the server explicitly:

```bash
dart pub publish --server https://pub.dev
```
