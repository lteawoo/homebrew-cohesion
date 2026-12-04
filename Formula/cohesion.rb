class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.25.0"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.25.0/cohesion_0.25.0_apple_darwin_arm64.tar.gz"
      sha256 "4c3d6471a9aae2e764678e17ccdd04f6c87ccf3e25744c230fa6d3f64d96ed39"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.25.0/cohesion_0.25.0_apple_darwin_amd64.tar.gz"
      sha256 "797e54b7dc3b1c083304d820365db3157f94eae3e4c6f1005841a3ff803d58a3"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.25.0/cohesion_0.25.0_linux_arm64.tar.gz"
      sha256 "6924041f6b05a0adbfa8dbfa8ac6c674c79b8263dee380710559d7256feb0e17"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.25.0/cohesion_0.25.0_linux_amd64.tar.gz"
      sha256 "2c48fe90bc804431ca19056d1e4f1777b67fa925e0bc79d7637656579fd40175"
    end
  end

  def install
    bin.install "cohesion"
    bin.install "cohesion-updater"
    pkgshare.install "README.md"
    pkgshare.install "PDF-RENDERER.txt" if File.exist?("PDF-RENDERER.txt")
    pkgshare.install "config/config.prod.yaml"
  end

  def post_install
    runtime_dir = var/"cohesion/runtime"

    (runtime_dir/"data").mkpath
    (runtime_dir/"logs").mkpath
  end

  service do
    run [opt_bin/"cohesion"]
    service_env = {
      COHESION_INSTALL_CHANNEL: "homebrew",
      COHESION_RUNTIME_ROOT: (var/"cohesion/runtime").to_s,
    }
    if OS.linux?
      legacy_state = Pathname.new("/var/lib/cohesion")
      if legacy_state.writable? && (legacy_state/"config/config.prod.yaml").readable?
        service_env[:COHESION_STATE_ROOT] = legacy_state.to_s
      else
        service_env[:COHESION_STATE_ROOT] = (var/"cohesion").to_s
      end
    end
    environment_variables service_env
    working_dir (var/"cohesion").to_s
    keep_alive true
    log_path var/"log/cohesion.log"
    error_log_path var/"log/cohesion.error.log"
  end

  def caveats
    <<~EOS
      Cohesion stores config/, data/ and secrets/ under its state directory.
      macOS: ~/.cohesion
      Linux services: #{var}/cohesion, or /var/lib/cohesion if its state directory is
      writable and its config is readable by the service account. Direct Linux runs
      normally use ~/.cohesion. Set COHESION_STATE_ROOT to the service's state directory
      when running password recovery for that service.

      Start the service:
        brew services start cohesion

      Stop the service:
        brew services stop cohesion

      Update the package:
        brew upgrade cohesion

      In-app self-update is disabled for Homebrew installs.
    EOS
  end

  test do
    assert_predicate bin/"cohesion", :exist?
    assert_predicate bin/"cohesion-updater", :exist?
    assert_predicate pkgshare/"config.prod.yaml", :exist?
  end
end
