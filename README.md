# homebrew-tap

Homebrew formulae for [hev](https://github.com/hev) tools.

```bash
brew install hev/tap/factory
```

## What is here

- **[factory](https://github.com/hev/factory)** — orchestrate a crew of coding
  agents on a Mac you own. macOS only: it is built on launchd, tmux and the
  login keychain.

## Vouch

On Apple Silicon Macs, `brew install hev/tap/hev` includes Vouch, as does
the compatibility package `hev/tap/kit`. Intel Macs and Linux skip it.
For Vouch alone on an Apple Silicon Mac, run `brew install hev/tap/vouch`.
Review [the formula](Formula/vouch.rb) before approving any Homebrew trust
request. If you trust individual formulae, review Vouch separately.

Homebrew downloads the prebuilt [Vouch v0.6.0 release](https://github.com/hev/vouch/releases/tag/v0.6.0).
No Rust toolchain is required. The formula pins the archive SHA256 verified
against the release's GPG-signed provenance. The macOS binaries are ad hoc
signed. Run `brew test hev/tap/vouch` to check the installation. Installing
Vouch starts no agent and changes no authentication settings.

### Before activating

Read the [local setup guide](https://github.com/hev/vouch/blob/v0.6.0/docs/local-sudo.md).
Keep an independent administrator recovery path and back up authentication
configuration and identity state. To opt in, run `vouch-laptop-setup --local`
as the logged-in Mac user with an unlocked keychain. It requests elevation,
configures an identity and login agent, and can install a sudo approval
plugin and a passwordless sudoers rule. Contextual PAM is a separate opt-in.

If Oshioki is active, keep its installation and backups. Review existing
agents, plugins and sudoers rules with your administrator before switching.
Avoid running both approval systems together. With default state paths and
no Vouch agent.json, setup copies existing identity files from
`~/.config/oshioki` when its agent.json exists. Verify the fingerprint and
host pins before retiring Oshioki.

Before activation, remove dependent packages first if uninstalling Vouch.
After activation, restore and verify the previous authentication policy,
agent and identity before removing the keg. Homebrew uninstall or downgrade
cannot revert system files, login jobs, Keychain changes or remote pins.

## Formula maintenance

Maintain Vouch here. Before updating the formula, verify the signed tag and
commit against the [release policy](https://github.com/hev/vouch/blob/v0.6.0/docs/releases.md).
Verify `RELEASE-PROVENANCE.json.asc` with the approved GPG fingerprint
`3786A466C992F44F8B9991ED2CA5537D5B324771`. Match the repository, tag object,
commit and version, then compare the signed digests with the downloaded
archive and `SHA256SUMS`. Update the formula and its revision test together.

Each other formula is written by the release workflow in each tool's own repo, and
an edit made here is overwritten by the next release. For `factory` that is
[`.github/factory.rb.tmpl`](https://github.com/hev/factory/blob/main/.github/factory.rb.tmpl)
and [`.github/bump-tap.sh`](https://github.com/hev/factory/blob/main/.github/bump-tap.sh).
