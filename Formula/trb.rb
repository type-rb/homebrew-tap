class Trb < Formula
  desc "Native compiler for the TypeRB programming language"
  homepage "https://github.com/type-rb/type-rb"
  version "0.5.0-alpha.4"
  license "MIT"

  depends_on arch: :arm64

  on_macos do
    url "https://github.com/type-rb/type-rb/releases/download/v0.5.0-alpha.4/trb_0.5.0-alpha.4_darwin_arm64.tar.gz"
    sha256 "7f95d8b686777a1efade3d45223a93ac933ea5321ac06019592e26977b6060de"
  end

  on_linux do
    url "https://github.com/type-rb/type-rb/releases/download/v0.5.0-alpha.4/trb_0.5.0-alpha.4_linux_arm64.tar.gz"
    sha256 "c39f9525cfa56eae8ec0d5be36cbf1a7103fc49b219ae3fb8b2a0efb68cd80bb"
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
