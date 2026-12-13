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

`Formula/kiri-link.rb` builds the host binary from a pinned source archive
(`desktop/` Go module) with `-ldflags "-X main.version=0.1.0"`. Once a
`v0.1.0` release with binary archives exists, the formula will switch from
source build to the release tarball.

Useful checks:

```bash
brew audit --formula ./Formula/kiri-link.rb
brew install --build-from-source ./Formula/kiri-link.rb
brew services info kiri-link
```

## License

MIT, see `LICENSE`.
