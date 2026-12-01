class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.10.0"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.10.0/cohesion_0.10.0_apple_darwin_arm64.tar.gz"
      sha256 "da3349337a98b242f6119533c2335b30bf6097e743cc427a239134b6d0ff148c"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.10.0/cohesion_0.10.0_apple_darwin_amd64.tar.gz"
      sha256 "1295a0cd093436c65f83eb9a2b3a227261b233443c191b6bd6f0f147e11e58e2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.10.0/cohesion_0.10.0_linux_arm64.tar.gz"
      sha256 "831176429029b8a61a627d02a5210e98da8a5e6f59f913daab7f2f77ec578fa2"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.10.0/cohesion_0.10.0_linux_amd64.tar.gz"
      sha256 "3fd0a38ca95a7e43326e907c3152b152a31ae9c416bee434876cae85e73eda06"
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
