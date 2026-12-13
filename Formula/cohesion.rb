class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.33.1"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.33.1/cohesion_0.33.1_apple_darwin_arm64.tar.gz"
      sha256 "6454d996e9b67da41629f2a1df52c5ee67ad6cb142d3d2414114ac466a2c24a5"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.33.1/cohesion_0.33.1_apple_darwin_amd64.tar.gz"
      sha256 "f2775229b598b59eb38065e024b12bc7e1d0c219a8b6d68a657cf65a7fd15e2b"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.33.1/cohesion_0.33.1_linux_arm64.tar.gz"
      sha256 "851aa18ca9ada78ca5deb9a323db18bb37f89999d2b6a7d8a4f08e20c2794f3f"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.33.1/cohesion_0.33.1_linux_amd64.tar.gz"
      sha256 "7ec5e8da731b02b266205e106cdffd772e88fd1ae39f76fc6cada303dd83284f"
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
