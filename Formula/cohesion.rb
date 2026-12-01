class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.14.0"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.14.0/cohesion_0.14.0_apple_darwin_arm64.tar.gz"
      sha256 "f86617bb4fb4a3b895ba2ffd5223279ef66af3ecb1934b34b9f897380edb9022"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.14.0/cohesion_0.14.0_apple_darwin_amd64.tar.gz"
      sha256 "01e2b79aeadc3f88c503b5619f07119f9b880fb4646105da3aefba9cad4d6d72"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.14.0/cohesion_0.14.0_linux_arm64.tar.gz"
      sha256 "33a008fc43cd50e1522d53c202960ecc75e539281b81836ef1aa2b4d38ba702c"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.14.0/cohesion_0.14.0_linux_amd64.tar.gz"
      sha256 "ae629b714f5a9fa73ae01654889f38dd108befdd714036fb17ec6ea505b6cb84"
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
