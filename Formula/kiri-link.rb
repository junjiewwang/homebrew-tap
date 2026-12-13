class KiriLink < Formula
  desc "Host-to-Kiri-VM connector: container IPs, gateway, DNS and MCP"
  homepage "https://github.com/junjiewwang/kiri-link"
  # Pinned source archive (no release tag yet). A release tarball will replace
  # this once v0.1.0 is tagged; the checksum belongs to this exact commit.
  url "https://github.com/junjiewwang/kiri-link/archive/613cdd48bdf5f315534f90fa3a67297b178ba3d7.tar.gz"
  version "0.1.0"
  sha256 "6659d9ce73652370653082477f0ab0695d0d8b9aedd23a0a25ea67894013b947"
  revision 1
  license "MIT"

  depends_on "go" => :build

  def install
    cd "desktop" do
      system "go", "build", "-ldflags", "-s -w -X main.version=#{version}", "-o", "kiri-link", "."
      bin.install "kiri-link"
    end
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
      Kiri Link needs a Kiri VM with UDP relay (libracoder/kiri#1329) and the
      kiri-link-vm connector deployed there (see the project's deploy-kiri.sh).
      Add the container networks to the config file, then start the root service:
        #{HOMEBREW_PREFIX}/etc/kiri-link.conf
        sudo brew services start kiri-link

      Dashboard: http://127.0.0.1:2521/
      MCP (stdio): kiri-link mcp -port 2521
    EOS
  end

  service do
    run ["sudo", opt_bin/"kiri-link", "-config", HOMEBREW_PREFIX/"etc/kiri-link.conf"]
    working_dir var
    keep_alive true
    log_path var/"log/kiri-link.log"
    error_log_path var/"log/kiri-link.log"
  end
end
