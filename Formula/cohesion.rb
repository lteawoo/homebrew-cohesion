class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.29.1"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.29.1/cohesion_0.29.1_apple_darwin_arm64.tar.gz"
      sha256 "e166859b31d2ba9396bb70e2a09ded8822da1ee0f84e96f752158074e4caf6a1"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.29.1/cohesion_0.29.1_apple_darwin_amd64.tar.gz"
      sha256 "867f939a6cd97add8d3cc110af850bc1ef96de3913bcb000d73318120fcb4922"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.29.1/cohesion_0.29.1_linux_arm64.tar.gz"
      sha256 "0c754d254451093e375d5515f7d1aa646924b82eb3a068fac521d6b0bbd9f20a"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.29.1/cohesion_0.29.1_linux_amd64.tar.gz"
      sha256 "b13a7dcb8abaf7738c2757106a0af1dbc737aa1f6569b93c93fa71b60c152a43"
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
