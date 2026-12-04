class Resh < Formula
  desc "Native macOS project launcher for Rex"
  homepage "https://github.com/CruelAddict/resh"
  if Hardware::CPU.arm?
    url "https://github.com/CruelAddict/resh/releases/download/v0.1.9/resh-macos-arm64.tar.gz"
    sha256 "ff465aa6f23c96a0d20305be965bcd15aaaa0fe170b4888ead012fd4a142c2d7"
  else
    url "https://github.com/CruelAddict/resh/releases/download/v0.1.9/resh-macos-x86_64.tar.gz"
    sha256 "24fd9b75cc6fdc9f18d8c20d57cf7eaca9e90a0cb97a7b69aed20c53fa64e6ca"
  end
  version "0.1.9"
  license "MIT"

  depends_on macos: :sequoia

  def install
    libexec.install "resh", "resh_Resh.bundle", "rex-actions.lua"
    # Launch next to the SwiftPM resource bundle through a stable path.
    (bin/"resh").write_env_script opt_libexec/"resh", {}
    # Existing installations load this file through a link to opt_libexec.
    (libexec/"resh.lua").write Utils.safe_popen_read(
      libexec/"resh", "print-rex-startup-lua", "--executable", HOMEBREW_PREFIX/"bin/resh"
    )
  end

  def caveats
    <<~EOS
      To complete the installation, run:
        resh setup

      Make sure Remote Control is enabled in Rex Settings → General → Client Info.
    EOS
  end

  test do
    assert_match "Usage: resh setup", shell_output("#{bin}/resh setup --help")
    assert_match 'name = "resh_serve"', shell_output("#{bin}/resh print-rex-startup-lua")
    assert_equal "project", shell_output("#{bin}/resh --name #{testpath}/project").strip
    assert_match "Valid", shell_output("#{bin}/resh --check-config")
  end
end
