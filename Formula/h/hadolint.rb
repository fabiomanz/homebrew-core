class Hadolint < Formula
  desc "Smarter Dockerfile linter to validate best practices"
  homepage "https://github.com/hadolint/hadolint"
  url "https://hackage.haskell.org/package/hadolint-2.19.0/hadolint-2.19.0.tar.gz"
  sha256 "5853cf91382fe9f9e4cd247fed33843094384458eab92a678bf0f2f839252273"
  license "GPL-3.0-only"

  bottle do
    root_url "https://github.com/fabiomanz/intel-bottles/releases/download/bottles"
    sha256 cellar: :any, tahoe: "8470b4ccd03a6e0cc53450d9402e7ad49c5842f012f5ce42be2cd89a2fa2fb26"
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
