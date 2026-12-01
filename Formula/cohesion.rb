class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.9.2"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.2/cohesion_0.9.2_apple_darwin_arm64.tar.gz"
      sha256 "ace6e6edadc4c7a129ebb7e3874257dca60361965917b3de97157447eefe27db"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.2/cohesion_0.9.2_apple_darwin_amd64.tar.gz"
      sha256 "7ac651e7816423b28e2f9d6733a18609da879a05f1278e360c99814157ff4501"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.2/cohesion_0.9.2_linux_arm64.tar.gz"
      sha256 "675eb2c28d363fd15cb36c76f85bf2500b7af6491ddd7ec0ee5e540ed4c62498"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.2/cohesion_0.9.2_linux_amd64.tar.gz"
      sha256 "fcd95f36dd493f249f0f1c0711642bdd89617ddd1764272b1e72ee0f7a90e277"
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
    environment_variables COHESION_RUNTIME_ROOT: (var/"cohesion/runtime").to_s
    working_dir (var/"cohesion").to_s
    keep_alive true
    log_path var/"log/cohesion.log"
    error_log_path var/"log/cohesion.error.log"
  end

  def caveats
    <<~EOS
      Cohesion config path:
        ~/.cohesion/config/config.prod.yaml

      Cohesion data path:
        ~/.cohesion/data/cohesion.db

      Cohesion secrets path:
        ~/.cohesion/secrets/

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
