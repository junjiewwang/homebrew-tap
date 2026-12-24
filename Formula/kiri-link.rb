class KiriLink < Formula
  desc "Host-to-Kiri-VM connector: container IPs, gateway, DNS and MCP"
  homepage "https://github.com/junjiewwang/kiri-link"
  url on_arch_conditional(
    arm:   "https://github.com/junjiewwang/kiri-link/releases/download/v0.2.0/kiri-link_0.2.0_darwin_arm64.tar.gz",
    intel: "https://github.com/junjiewwang/kiri-link/releases/download/v0.2.0/kiri-link_0.2.0_darwin_amd64.tar.gz",
  )
  sha256 on_arch_conditional(
    arm:   "ffc48fbdfede946aaed10eec9479951fe72ce8cf116b23b7b198979210965234",
    intel: "7f38430783efaee883519c4242ba10744bae89074b046f385d5ba3defbbdcdba",
  )
  license "MIT"

  depends_on :macos

  def install
    bin.install "kiri-link"
    (buildpath/"kiri-link.conf").write <<~EOS
      # Kiri Link configuration (see https://github.com/junjiewwang/kiri-link)
      # addr 192.168.252.1/24
      # mtu 1400
      # host 127.0.0.1
      # port 2521
      # vm-http-port 2522
      # route 172.17.0.0/16
      # route 172.18.0.0/16 expose
      # iptables 172.17.0.0/16+172.18.0.0/16
      # container-dns docker
      # container-dns-port 53534
      # capture on
    EOS
    etc.install "kiri-link.conf"
  end

  def caveats
    <<~EOS
      Kiri Link needs Kiri 0.3.4 or newer on macOS and the kiri-link-vm
      connector deployed in the VM (see the project's deploy-kiri.sh).
      Add the container networks to the config file, then start the root service:
        #{HOMEBREW_PREFIX}/etc/kiri-link.conf
        sudo brew services start kiri-link

      Dashboard: http://127.0.0.1:2521/
      MCP (stdio): kiri-link mcp -port 2521
    EOS
  end

  service do
    run [opt_bin/"kiri-link", "-config", HOMEBREW_PREFIX/"etc/kiri-link.conf"]
    working_dir var
    keep_alive true
    log_path var/"log/kiri-link.log"
    error_log_path var/"log/kiri-link.log"
  end

  test do
    assert_match "-config", shell_output("#{bin}/kiri-link -h 2>&1")
  end
end
