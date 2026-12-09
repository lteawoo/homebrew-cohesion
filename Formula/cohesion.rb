class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.29.3"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.29.3/cohesion_0.29.3_apple_darwin_arm64.tar.gz"
      sha256 "7b59fad640ebcbf754664e407d1b680c1b454c5b2d5b667b2d57cd7949f76d95"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.29.3/cohesion_0.29.3_apple_darwin_amd64.tar.gz"
      sha256 "a857161b3553c40aee0f45669052132ae5cb3c9c62cd0d11715e404cd7c0453c"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.29.3/cohesion_0.29.3_linux_arm64.tar.gz"
      sha256 "41af87b322c0beb8085f609d8070b081e24e3a8cbadc9411346f4a6fd51b34e1"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.29.3/cohesion_0.29.3_linux_amd64.tar.gz"
      sha256 "62a1fb4253b3e8cd55b7225c8940c768f76250c6bf103455fc2f32c683e34f36"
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
