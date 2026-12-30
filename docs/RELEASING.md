# Releasing and updates

Transfer is released by the script it shares with the author's other Mac apps, in [shreeve/homebrew-tap](https://github.com/shreeve/homebrew-tap/tree/main/release). That page has the steps and the one-time setup. Releases are built on a Mac, not in CI: Transfer needs the macOS 27 SDK and the Xcode 27 toolchain.

```bash
cd ~/Data/Code/homebrew-tap
release/release transfer X.Y.Z --dry-run    # build and notarize; publish nothing
release/release transfer X.Y.Z              # publish, and update the Homebrew cask
```

First add the version's section to `CHANGELOG.md` under `## X.Y.Z — <date>` and commit it on `main`. It becomes the GitHub release notes and what Sparkle shows in the update window.

## What is Transfer's own

| Piece | Where | Does |
| --- | --- | --- |
| Settings | `release/apps/transfer.sh` in the tap | Names, the lowest macOS, and how to build and stamp a version |
| Installer | `install.sh` | A rendered copy of the shared installer; change the shared one. `Scripts/install.sh` runs it for old links |
| Build | `Scripts/package-app.sh` | Builds the app, embeds Sparkle, signs every piece (ad hoc, or with `SIGN`'s identity, the hardened runtime and a timestamp) and prints the app's path. Fails unless it signs as `com.github.shreeve.transfer` |
| Entitlements | `Support/Transfer.entitlements` | Lets the hardened app send Apple events: Open in Terminal drives Terminal and iTerm2 |
| Update settings | `Support/Info.plist` | `SUFeedURL` is the latest release's `appcast.xml`; `SUPublicEDKey` is the key updates must be signed with. Sparkle starts only when the key is set |
| Website | `website/dist` | The release rebuilds it with the version and pushes it with the tag, and GitHub Pages deploys it. This needs a Rip checkout |

Up to 2.0.0, updates were signed with a key Transfer shared with Whisk. 2.1.0 moved to its own, named `transfer` in the login keychain. Older copies accept 2.1.0 because its Developer ID is the same.

## Testing an update before shipping it

1. Dry-run the new version, then write a feed for a local server beside its disk image: Sparkle's `generate_appcast --account transfer --download-url-prefix http://127.0.0.1:8765/ <folder>`.
2. Serve the folder: `python3 -m http.server 8765 --bind 127.0.0.1`.
3. Install the current release in a folder: `curl -fsSL …/install.sh | DEST=/tmp/t bash`.
4. Point Transfer at the feed: `defaults write com.github.shreeve.transfer SUFeedURL http://127.0.0.1:8765/appcast.xml`.
5. Quit any running Transfer, open the copy in `/tmp/t`, and choose **Check for Updates…**.
6. Clean up: `defaults delete com.github.shreeve.transfer SUFeedURL`, stop the server and delete the folders.

## If something goes wrong

- **Notarization is refused.** The script prints Apple's log, which names each file: usually a piece signed without the hardened runtime or a timestamp, or a new executable that `package-app.sh` does not sign.
- **A rerun is refused because a release exists.** A killed run may leave a draft: `gh release delete vX.Y.Z --repo shreeve/transfer`.
- **Installed copies do not see the new version.** The release must be the repository's latest, and its version higher than theirs.
- **A bad release is out.** Publish a fixed, higher version. Sparkle only moves forward; deleting a release does not roll anyone back.
