class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.12.0"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.12.0/cohesion_0.12.0_apple_darwin_arm64.tar.gz"
      sha256 "c62aab0786b45f4a3f9f934273d250d07abd409f8bb04d43ebf2db3ff63020f1"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.12.0/cohesion_0.12.0_apple_darwin_amd64.tar.gz"
      sha256 "d6f6a72f42502db40b8dd85ecfd949695869528a1360125b45c265fcc5b4c572"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.12.0/cohesion_0.12.0_linux_arm64.tar.gz"
      sha256 "2f8d8b30c835cfca45261e70a134c4b7cd0bf17518912c5d2cddd3a3e411f4c2"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.12.0/cohesion_0.12.0_linux_amd64.tar.gz"
      sha256 "cd7bb973ef3110e04d66610635f790256e6189dea1455d78453ddeac28ad8821"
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
