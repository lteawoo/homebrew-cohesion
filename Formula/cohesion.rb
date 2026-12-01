class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.11.0"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.11.0/cohesion_0.11.0_apple_darwin_arm64.tar.gz"
      sha256 "2bb51b2faecc14c7b7b06166f76784e9931b025712e5ea3b8f79b7eea0a9b80b"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.11.0/cohesion_0.11.0_apple_darwin_amd64.tar.gz"
      sha256 "d68bff0a6c1205bd3604866c589a87c699af84b1f3fef41a7adec4d4ec9f7994"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.11.0/cohesion_0.11.0_linux_arm64.tar.gz"
      sha256 "15cf06f7cef456241e6aa53be3facc8954c333f2d0086537187acfd9672be768"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.11.0/cohesion_0.11.0_linux_amd64.tar.gz"
      sha256 "9e576f1cb20f229e9c944609ed3147caffad36a6b41445c5a7c24a3dcf2848f4"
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
