class KiriLink < Formula
  desc "Host-to-Kiri-VM connector: container IPs, gateway, DNS and MCP"
  homepage "https://github.com/junjiewwang/kiri-link"
  url on_arch_conditional(
    arm:   "https://github.com/junjiewwang/kiri-link/releases/download/v0.1.0/kiri-link_0.1.0_darwin_arm64.tar.gz",
    intel: "https://github.com/junjiewwang/kiri-link/releases/download/v0.1.0/kiri-link_0.1.0_darwin_amd64.tar.gz",
  )
  sha256 on_arch_conditional(
    arm:   "b645d8ea9dd44cb25c7043c1825989a33ae689e1224af4ed5a16984a13f23e1a",
    intel: "4d4a5dd5b71a5a57898b335c156d53451ddcc8c276ed4f7d9683220f133827b1",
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
