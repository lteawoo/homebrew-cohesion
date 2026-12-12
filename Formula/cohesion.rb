class Cohesion < Formula
  desc "Self-hosted file service for browsing and sharing files"
  homepage "https://github.com/lteawoo/Cohesion"
  version "0.32.1"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.32.1/cohesion_0.32.1_apple_darwin_arm64.tar.gz"
      sha256 "49a81d245dee7f49cfa662ae4475bbd3f358932aa3a660383439171606b4c379"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.32.1/cohesion_0.32.1_apple_darwin_amd64.tar.gz"
      sha256 "f494eaac7a86ffc39006a66ee7ce699b5b1305dbe73e537e2a072fb3ee0dfb52"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.32.1/cohesion_0.32.1_linux_arm64.tar.gz"
      sha256 "0085031f8826e81c3800f064cd829d9c32f5951444431e56e0d6a9f8971c9362"
    else
      url "https://github.com/lteawoo/Cohesion/releases/download/v0.32.1/cohesion_0.32.1_linux_amd64.tar.gz"
      sha256 "a0d75bb4adbd7ccd18e54ed57e5286d59d81ce47b47aa1dd5246a1f28e1b87d9"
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
