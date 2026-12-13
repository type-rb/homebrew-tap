class Trb < Formula
  desc "Native compiler for the TypeRB programming language"
  homepage "https://github.com/type-rb/type-rb"
  version "0.5.0-alpha.5"
  license "MIT"

  depends_on arch: :arm64

  on_macos do
    url "https://github.com/type-rb/type-rb/releases/download/v0.5.0-alpha.5/trb_0.5.0-alpha.5_darwin_arm64.tar.gz"
    sha256 "c199bc9d8dd82be838f8101b01c941ca9586ec0f918880e3388d9ac99af8513b"
  end

  on_linux do
    url "https://github.com/type-rb/type-rb/releases/download/v0.5.0-alpha.5/trb_0.5.0-alpha.5_linux_arm64.tar.gz"
    sha256 "68aa800e2b4ea0709adb2bc2bddc433c9284d77e48e2fbeae50ed2d29b677c6c"
  end

  def install
    libexec.install Dir["*"]
    bin.write_exec_script libexec/"trb"
  end

  def caveats
    <<~EOS
      The v0.5 alpha uses the Native compiler. Native builds need the system C toolchain.
      On Linux, install ld.lld from your system package manager.
      Supported projects can also emit Go, Ruby, or TypeScript source.
      Install type-rb/tap/trbg alongside trb to use the Go compiler.
    EOS
  end

  test do
    reported = shell_output("#{bin}/trb --version")
    assert_match "trb #{version}", reported
    assert_equal reported, shell_output("#{bin}/trb -v")
    (testpath/"trbconfig.jsonc").write <<~JSON
      {"name":"brew-smoke-test","version":"0.1.0","mode":"trb","sourceDir":"src","outDir":"build"}
    JSON
    (testpath/"src").mkpath
    (testpath/"src/main.trb").write <<~TRB
      def main()
        puts(40 + 2)
        return
      end
    TRB
    assert_equal "42", shell_output("#{bin}/trb run").strip
  end
end
