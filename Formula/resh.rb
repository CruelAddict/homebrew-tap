class Resh < Formula
  desc "Native macOS project launcher for Rex"
  homepage "https://github.com/CruelAddict/resh"
  if Hardware::CPU.arm?
    url "https://github.com/CruelAddict/resh/releases/download/v0.1.10/resh-macos-arm64.tar.gz"
    sha256 "f4dd4ca2f70abf970513fa038dffb65bf8eee566a14693336af0e5f4bf089a77"
  else
    url "https://github.com/CruelAddict/resh/releases/download/v0.1.10/resh-macos-x86_64.tar.gz"
    sha256 "dc841579c32aa1c56e2ff63617da2a96d74f01a92394a2743331277910a9161b"
  end
  version "0.1.10"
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
