class Trbg < Formula
  desc "Go implementation of TypeRB"
  homepage "https://github.com/type-rb/type-rb-go"
  version "0.5.0-alpha.7"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.7/trbg_0.5.0-alpha.7_darwin_arm64.tar.gz"
      sha256 "007ebb05a24f0694672b210fe937541bcf922152ab5957b5fa0eee53bf5afd60"
    end
    on_intel do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.7/trbg_0.5.0-alpha.7_darwin_amd64.tar.gz"
      sha256 "8187a8a45fad6bd675e908b0c03ca3c18a0e6df7a3da4a153cbe30d96dba60d7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.7/trbg_0.5.0-alpha.7_linux_arm64.tar.gz"
      sha256 "92a3c0f0508c9127b0ce2bc8103e13b78d6146c2321743bafcaf70886f03c367"
    end
    on_intel do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.7/trbg_0.5.0-alpha.7_linux_amd64.tar.gz"
      sha256 "f77055ee10e69449c79fcac6ea6cebbb44fa0adc749f5fe525cb4d6cf2ebf4dc"
    end
  end

  def install
    bin.install "trbg"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/trbg --version").strip

    (testpath/"trbconfig.jsonc").write <<~JSON
      {
        "name": "brew-smoke-test",
        "version": "0.1.0",
        "mode": "go",
        "sourceDir": "src",
        "outDir": "build",
        "packageManagement": "external",
        "go": {
          "module": "example.com/brew-smoke-test",
          "version": "1.27"
        }
      }
    JSON
    (testpath/"src").mkpath
    (testpath/"src/main.trb").write <<~TRB
      import trb/std/io

      def main()
        IO.puts("installed with Homebrew")
        return
      end
    TRB

    system bin/"trbg", "fmt", testpath/"src/main.trb"
    system bin/"trbg", "build", "--config", testpath/"trbconfig.jsonc"
    entries = Dir[testpath/"build/trb/entry/*/main.go"]
    assert_equal 1, entries.length
    sources = Dir[testpath/"build/trb/application/*.go"].map { |path| File.read(path) }.join("\n")
    assert_match "fmt.Println(\"installed with Homebrew\")", sources
  end
end
