class Ssldump < Formula
  desc "SSLv3/TLS network protocol analyzer"
  homepage "https://adulau.github.io/ssldump/"
  url "https://github.com/adulau/ssldump/archive/refs/tags/v1.9.tar.gz"
  sha256 "c81ce58d79b6e6edb8d89822a85471ef51cfa7d63ad812df6f470b5d14ff6e48"
  license "BSD-4-Clause"

  bottle do
    rebuild 1
    manifest_sha256 "2ee1443f9d2d54a46942abcd32724ab073f2616b7827062cfda70c08802b3a47"
    sha256 cellar: :any, arm64_golden_gate: "b6444524a1cf0bb3ba16def4e78ff1955b668e57f4b9e9ee07f4af4d34ee1d8c"
    sha256 cellar: :any, arm64_tahoe:       "386173fb9a9558e4ad366c1a30fedcd370c0bd881c6d25b6bf9d5ea986ea5bef"
    sha256 cellar: :any, arm64_sequoia:     "3d96edb652a4ca6bc5f3d94ee144b0eb326af7211056f536412a2b26dc24b9dd"
    sha256 cellar: :any, arm64_linux:       "465a4486ae852499365c33840ff9a46c6175d57fc7786d36d495c7efdf068bef"
    sha256 cellar: :any, x86_64_linux:      "472d6e07dcb4c18244e5c9b494200e4171cd1fbe6a8d61859e5ff6b689206d82"
  end

  depends_on "cmake" => :build
  depends_on "json-c"
  depends_on "libnet"
  depends_on "libpcap"
  depends_on "openssl@4"

  # Backports to cleanly patch in OpenSSL 4 commit. These add FAN/1 TLS and X.509 fingerprints
  patch do
    url "https://github.com/adulau/ssldump/commit/57cdc49e4bfaf87ac43566fc1b8d7281860421a4.patch?full_index=1"
    sha256 "70a975828ec7103bd223ef06c60b8a8068982d1c9062b49fc0327c1204b91cbc"
    type :backport
  end
  patch do
    url "https://github.com/adulau/ssldump/commit/8ad55683cc0186600c085d33be5a5b627db78467.patch?full_index=1"
    sha256 "f5bb584f4eb744d990e56724b6028caae7f0966b13665dc40c89e9d8236b5a6a"
    type :backport
  end

  # Backport OpenSSL 4 support
  patch do
    url "https://github.com/adulau/ssldump/commit/54db4651d10522c0af49ac8fa8937aba8258e83c.patch?full_index=1"
    sha256 "0b4867e3a22f3194d43d0cc751ad38079a4b49456d57d025dac8be06c4770eee"
    type :backport
    resolves "https://github.com/adulau/ssldump/pull/212"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"ssldump", "-v"
  end
end
