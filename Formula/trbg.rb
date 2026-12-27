class Trbg < Formula
  desc "Go implementation of TypeRB"
  homepage "https://github.com/type-rb/type-rb-go"
  version "0.5.0-alpha.6"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.6/trbg_0.5.0-alpha.6_darwin_arm64.tar.gz"
      sha256 "83f8ef2d67b8779e93fdf948b7cb00bfdf6874049629521ccbd4d11c5aecb1b9"
    end
    on_intel do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.6/trbg_0.5.0-alpha.6_darwin_amd64.tar.gz"
      sha256 "4dcbd4c255894aa0839feea43265d7355645367e2c5216e2f52d971f9d50bd85"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.6/trbg_0.5.0-alpha.6_linux_arm64.tar.gz"
      sha256 "0bafe5cc73e9e079a9683f997aa44dd581abeec74a6a642b1afe6ecb05a7c173"
    end
    on_intel do
      url "https://github.com/type-rb/type-rb-go/releases/download/v0.5.0-alpha.6/trbg_0.5.0-alpha.6_linux_amd64.tar.gz"
      sha256 "0cc73a25f631d1ea3d13b89f6baa62f02caa3aef6a0f8230a7022f783cb13ca7"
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
