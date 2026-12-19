class Hadolint < Formula
  desc "Smarter Dockerfile linter to validate best practices"
  homepage "https://github.com/hadolint/hadolint"
  url "https://hackage.haskell.org/package/hadolint-2.17.0/hadolint-2.17.0.tar.gz"
  sha256 "23e340e26453b48ab086946ff917a8243ccb9a5e78e2b8483534a00a36317601"
  license "GPL-3.0-only"

  bottle do
    root_url "https://github.com/fabiomanz/intel-bottles/releases/download/bottles"
    sha256 cellar: :any, tahoe: "99ff1e730f9495afc8488798bdae1987b958dcba3a22f46ca8911b25ae5dfd7d"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"
  uses_from_macos "xz"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Workaround for GHC 9.14 until hadolint allows parallel >= 3.3
    system "cabal", "v2-configure", "--allow-newer=base,time"

    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    df = testpath/"Dockerfile"
    df.write <<~DOCKERFILE
      FROM debian
    DOCKERFILE
    assert_match "DL3006", shell_output("#{bin}/hadolint #{df}", 1)
  end
end
