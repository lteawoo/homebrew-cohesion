class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.9.1"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.1/cohesion_0.9.1_apple_darwin_arm64.tar.gz"
      sha256 "6dc2561644236972534bae2108cae544bcad46ecb86a03b09b2a59534ac8f308"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.1/cohesion_0.9.1_apple_darwin_amd64.tar.gz"
      sha256 "fb19823d46e4940b4b1367f772387ee7dfee74e672a57e639e0a13d10b4468d5"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.1/cohesion_0.9.1_linux_arm64.tar.gz"
      sha256 "fa1f56e155704b3051300e5aa659acfdabdf713ab798b82cb885b4554b2ad900"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.9.1/cohesion_0.9.1_linux_amd64.tar.gz"
      sha256 "02b85500c271c25a0fc8929695bb8ad201234b6cf8a2de2089b6df5647fec342"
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
