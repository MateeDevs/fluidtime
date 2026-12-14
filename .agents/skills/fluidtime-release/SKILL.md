---
name: fluidtime-release
description: Publish a production release of Fluidtime for macOS on GitHub and verify delivery through the public Sparkle feed. Use when the user requests publication.
---

# Release Fluidtime

When the user invokes this skill to ship Fluidtime, that invocation authorizes the release commit, push, tag, asset uploads and publication as Latest. Run the workflow through verification of the public downloads. Follow the [project verification restrictions](../../../AGENTS.md) throughout. Installing or launching the app requires separate authorization.

## Release notes

Use the GitHub title `Fluidtime X.Y.Z` and the [release notes template](assets/release-notes.md) for the body. Compare the previous published release tag with the exact revision being released. Describe the net changes in English, with one concrete user-visible improvement or fix per bullet, most important first. Combine related commits. For a maintenance-only release, describe the actual maintenance work without promising a user-visible improvement.

Fill in the exact DMG filename, supported Macs, minimum macOS version and release tag from the packaged release. Keep the installation paragraph in every release. Put development checks in the handoff to the maintainer.

## Release workflow

1. **Select the revision and version.** Check the latest production release, its build number, and the intended changes. Use the requested version, or choose the next version from the changes since that release. Set `MARKETING_VERSION` to `X.Y.Z` and increase `CURRENT_PROJECT_VERSION` across the app configurations in `Fluidtime.xcodeproj/project.pbxproj`. Commit the version change and build that revision for tag `vX.Y.Z`. Keep unrelated local changes out of the release commit and build.
2. **Check and export.** Run the formatting, lint, diff and compilation checks in `AGENTS.md`. A release request alone leaves paused tests and manual app checks paused. Archive the Fluidtime scheme in Release configuration for the intended architecture. Use a Developer ID Application export when available. If Developer ID is unavailable, every production release is already authorized to use `Apple Distribution: Matee Devs s.r.o. (WNB34WBN42)`. Set `CODE_SIGN_STYLE=Manual` and `CODE_SIGN_IDENTITY` to that exact identity for the archive, then take the signed app from `Products/Applications/Fluidtime.app` inside the archive. Verify the final app with `codesign --verify --deep --strict` and check its signing authority, team, bundle ID (`cz.matee.fluidtime`), version, build, architectures and minimum macOS version. Report a blocker if neither authorized identity is available.
3. **Package the final app.** From the repository root, run the existing scripts in order. Use a fresh assets directory outside the checkout and the official tools from the project's pinned Sparkle distribution. The feed helper checks the release Mac's Keychain public key against `Configuration/Info.plist`.

   ```sh
   bash scripts/create-dmg.sh "$exported_app" "$assets_dir"
   bash scripts/create-update-feed.sh "$sparkle_dir" "$release_tag" "$assets_dir"
   ```

4. **Verify the assets.** In the assets directory run `shasum -a 256 -c "$dmg_filename.sha256"`. Inspect the generated `appcast.xml` item for the release version, build, Ed25519 archive signature, byte length, and tag-specific GitHub download URL for that DMG. Finalize the release notes against the artifact.
5. **Publish on GitHub.** Push the release revision and its matching tag following repository branch rules. Publish the release as Latest with the standardized notes, DMG, its `.dmg.sha256`, and `appcast.xml`. With `gh release create`, pass all three files together with `--verify-tag`, `--latest`, `--title` and `--notes-file`. If publication fails partway, inspect the remote tag, release and assets before retrying. Stop on a conflicting tag or published asset and report the discrepancy.
6. **Verify public delivery.** Fetch the feed without credentials from the exported app's `SUFeedURL`. Confirm that its item identifies the new build and points to this release's DMG. Download that DMG and its published checksum, verify the checksum, and compare all three downloaded files with the local release assets. Report the release link, version/build, architecture, signing identity and checks actually performed. Report compilation, tests and live app verification separately.
