class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.9.3"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.3/cohesion_0.9.3_apple_darwin_arm64.tar.gz"
      sha256 "0cfa14ee82f89a84b1142a6a178e3da7895c01d805c64b6b2887a4f29b16ee62"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.3/cohesion_0.9.3_apple_darwin_amd64.tar.gz"
      sha256 "459a523cfb90a0252a8848d52908cd72e984a5c3714f3a57e28638211e158594"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.3/cohesion_0.9.3_linux_arm64.tar.gz"
      sha256 "d6ab0dedb5e5b59a06152ea25295e780b55d84d83fd54f8c51f5c24d99398429"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.3/cohesion_0.9.3_linux_amd64.tar.gz"
      sha256 "5ff076e3cfa489ed69597197f24c54be19340fbc2622c67f8554622a3ec83575"
    end
  end

  def install
    bin.install "cohesion"
    bin.install "cohesion-updater"
    pkgshare.install "README.md"
    pkgshare.install "config/config.prod.yaml"
  end

  def post_install
    runtime_dir = var/"cohesion/runtime"

    (runtime_dir/"data").mkpath
    (runtime_dir/"logs").mkpath
  end

  service do
    run [opt_bin/"cohesion"]
    service_env = { COHESION_RUNTIME_ROOT: (var/"cohesion/runtime").to_s }
    if OS.linux?
      # Keep using state prepared for an existing service account.
      legacy_config = Pathname.new("/var/lib/cohesion/config/config.prod.yaml")
      service_env[:COHESION_STATE_ROOT] = (legacy_config.readable? ? "/var/lib/cohesion" : (var/"cohesion").to_s)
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
      Linux services: #{var}/cohesion, or /var/lib/cohesion for an existing readable installation.
      Set COHESION_STATE_ROOT to the same directory when running password recovery on Linux.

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
