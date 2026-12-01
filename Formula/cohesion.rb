class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.13.0"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.13.0/cohesion_0.13.0_apple_darwin_arm64.tar.gz"
      sha256 "b5deedbead68d605a1d2002d7074f85640cb0237ab5ac9b6f39403b746808dd2"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.13.0/cohesion_0.13.0_apple_darwin_amd64.tar.gz"
      sha256 "b154a7e629916ff69501c3381ddd9dad0585551c49def8250ea0e7b2d6b4d8fa"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.13.0/cohesion_0.13.0_linux_arm64.tar.gz"
      sha256 "f7a351bf99c14c4f95fa4478189a247a4cb22c684c43e74a7b31524bc37ee34f"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.13.0/cohesion_0.13.0_linux_amd64.tar.gz"
      sha256 "61d71f3fe64c2c153e874218f7d72e002e3d5b98b79ddc7fedd56357eba7a7f0"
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
