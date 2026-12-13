class Trbg < Formula
  desc "Go implementation of TypeRB"
  homepage "https://github.com/type-rb/type-rb-go"
  version "0.5.0-alpha.5"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.5/trbg_0.5.0-alpha.5_darwin_arm64.tar.gz"
      sha256 "d422382491ea70379eef4a08e0cc75ed969c170234c5b7397bf223000fa3b778"
    end
    on_intel do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.5/trbg_0.5.0-alpha.5_darwin_amd64.tar.gz"
      sha256 "f12310ddec2fc27235f94838aa815b51f6d1fe0a92400abdc4e93104c22a4f3f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.5/trbg_0.5.0-alpha.5_linux_arm64.tar.gz"
      sha256 "7f13d84985b50e7b9ea54d2ac685ff6349b632e814985eb4dd88217e83df88eb"
    end
    on_intel do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.5/trbg_0.5.0-alpha.5_linux_amd64.tar.gz"
      sha256 "9a2c7b988ef24d68951eaff90515554dd4fa2f5351851ab46052dd048bef7b72"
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
