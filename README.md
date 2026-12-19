# Jojo distribution

Homebrew casks for Tessera and Jambor, plus WinGet proposal sources and the
Ubuntu APT archive generator for Jambor. Installers and game assets are hosted
on https://assets.jojo.dev.br and stay out of Git.

## Tessera

[Casks/tessera.rb](Casks/tessera.rb) installs the standalone disk usage explorer
on Apple silicon with macOS 14 or later. Once the release is available, use the
fully qualified token to select this tap.

```sh
brew tap 6a6f6a6f/distribution
brew install --cask 6a6f6a6f/distribution/tessera
brew upgrade --cask 6a6f6a6f/distribution/tessera
brew uninstall --cask 6a6f6a6f/distribution/tessera
```

The app is ad hoc signed without Developer ID or notarization. On macOS 26.6.2,
Homebrew installed the staged 0.1.0 DMG with quarantine intact, but Gatekeeper
rejected the installed app (exit 3). See [Apple support](https://support.apple.com/102445).
Keep quarantine enabled and assess first launch before making the cask available.

### Prepare a Tessera update

Use the accepted release directory and its independently recorded SHA-256.
Run the following in that directory, replacing the version and setting
`ACCEPTED_SHA256` to the digest approved during acceptance.

```sh
set -eu
version=0.1.0
image="Tessera-$version-osx-arm64.dmg"
test "$(stat -f %z "$image")" = "$(cat "$image.size")"
digest=$(shasum -a 256 "$image" | awk '{print $1}')
test "$digest" = "${ACCEPTED_SHA256:?missing approval digest}"
test "$(cat "$image.sha256")" = "$digest  $image"
printf '  version "%s"\n  sha256 "%s"\n' "$version" "$digest"
```

Update only those two stanzas. Run `brew style 6a6f6a6f/distribution/tessera`
and `brew audit --cask 6a6f6a6f/distribution/tessera` against the staged tap.
Use a disposable Homebrew prefix and app directory for installation tests.
Check the installed signature, quarantine, Gatekeeper result and uninstall.

Before merging the cask, verify the public image anonymously against the
same accepted file. Run this in the same shell after the DMG has been promoted.

```sh
public=$(mktemp)
curl --disable --fail --silent --show-error --proto '=https' \
  "https://assets.jojo.dev.br/tessera/$version/$image" --output "$public"
cmp "$image" "$public"
rm "$public"
```

Block publication if the download is unavailable or differs. Never replace a
published image or change its checksum in place. For rollback, revert the cask
to a previously verified safe version and have affected users uninstall and
reinstall it. Homebrew upgrade does not automatically downgrade installed apps.
If no safe version exists, withdraw the cask until a corrected release is ready.

## Jambor

There is one distribution channel. Pre-1.0 builds may ship ad-hoc (macOS) or
unsigned (Windows) installers; feeds remain RSA-authenticated. Do not reintroduce
retired `jambor-beta` / `Jojo.Jambor.Beta` package IDs or `/beta/` asset paths.

## Ubuntu APT archive

`apt/repository.py` generates the Ubuntu 26.04 archive (`Suite: ubuntu-26.04`) for
AMD64 and ARM64 from reviewed launcher `.deb` files. It uses Python, `dpkg-deb`,
`apt-ftparchive` and GnuPG; it does not rebuild application installers. Binary
packages/indexes belong on R2, not in this repository. `apt/keys/` contains public
keys only.

Run `python3 -m unittest discover -s apt -v` on Ubuntu with `apt-utils` and `gnupg`.
Tests use disposable keys and isolated APT lists; they do not install fixtures.
Jambor pins this generator's exact commit and performs protected publication.
See [APT operations](https://github.com/6a6f6a6f/jambor/blob/main/docs/apt-repository.md)
for enrollment, ownership, rotation, renewal and acceptance.

## Package layout

- `Casks/tessera.rb`: standalone Apple silicon DMG with a pinned SHA-256.
- `Casks/jambor.rb`: Homebrew cask with an immutable URL, explicit version and SHA-256.
- `downloads/stable.json`: site-facing installer matrix mirror used by catalog tooling.

This repository is a Homebrew tap. WinGet manifests are proposed to
`microsoft/winget-pkgs` through the `6a6f6a6f/winget-pkgs` fork; this Git repository
is not a WinGet source endpoint. Package availability in that catalog depends on
upstream acceptance.

## Publication

Generate package metadata from accepted launcher release manifests, preserving exact
artifact URLs and hashes. Never use mutable installer URLs or `sha256 :no_check`.
Retries reuse accepted bytes; corrections receive a higher version. Credentials and
private keys must never appear in this repository or untrusted pull-request jobs.

## Jambor self-update integration

The launcher owns mandatory application updates. Integration with installation records
still needs implementation and native validation:

- Homebrew casks declare `auto_updates true`. App updates carry the correct bundle
  version; the launcher does not modify Homebrew receipts or Caskroom metadata.
- Windows updates reconcile installed-version and uninstall registration only after
  successful installation. Use the chosen installer's supported mechanisms; never
  manually modify MSI-managed state or silently elevate.
- Test package-manager upgrades after self-updates and the reverse order, including
  reinstalls, recovery and removal. Preserve user data and prevent downgrades when
  catalog publication lags behind an installed release.

## References

- https://docs.brew.sh/Cask-Cookbook
- https://docs.brew.sh/Taps
- https://learn.microsoft.com/en-us/windows/package-manager/package/manifest
- https://learn.microsoft.com/en-us/windows/package-manager/package/repository
