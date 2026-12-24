# homebrew-tap

An independent Homebrew tap for `junjiewwang`, not a fork of any upstream tap.

## Usage

```bash
brew tap junjiewwang/tap
brew install kiri-link            # or: brew install junjiewwang/tap/kiri-link
```

`kiri-link` is the macOS host connector of
[`junjiewwang/kiri-link`](https://github.com/junjiewwang/kiri-link): TUN device,
container-name DNS, dashboard and MCP tools over a UDP tunnel to the Kiri VM.

After installing, edit `#{HOMEBREW_PREFIX}/etc/kiri-link.conf` (usually
`/opt/homebrew/etc/kiri-link.conf`), then run:

```bash
sudo brew services start kiri-link
```

Dashboard: `http://127.0.0.1:2521/`; MCP: `kiri-link mcp -port 2521`.
The VM-side counterpart is `ghcr.io/junjiewwang/kiri-link-vm`, deployed with
`bash deploy/deploy-kiri.sh` from the main project.

## Formula notes

`Formula/kiri-link.rb` installs the pre-built `kiri-link` binary from the
release's darwin archives: `on_arch_conditional` picks the arm64 or amd64
archive and its SHA-256 from `checksums.txt`. It is macOS-only
(`depends_on :macos`), has no build dependency on Go, and keeps the config
file and `service` block. Linux archives ship `kiri-link-vm` for the VM image
on GHCR; Windows is not a Homebrew target.

The formula is synced by hand after a release with
`.github/workflows/update-formula.yml` (`workflow_dispatch` with a tag input):
run `bash deploy/bump-formula.sh <tag>` in the main repo, or
`gh workflow run update-formula.yml --repo junjiewwang/homebrew-tap --ref main -f tag=<tag>`.
No cross-repository credentials are needed. The workflow verifies the tag,
both architecture branches (`Homebrew::SimulateSystem`), `ruby -c`,
`brew style` and `brew audit`, and only commits when the formula changed.

Useful local checks (with `checksums.txt` from the release):

```bash
bash script/update-formula.sh v0.2.0 checksums.txt
bash script/verify-formula.sh checksums.txt
brew style ./Formula/kiri-link.rb
brew services info kiri-link
```

## License

MIT, see `LICENSE`.
