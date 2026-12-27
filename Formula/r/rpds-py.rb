class RpdsPy < Formula
  desc "Python bindings to Rust's persistent data structures"
  homepage "https://rpds.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/df/04/a77c9b884034402146cfca306ee4d350f2d42551f21a4b8a31a51755f740/rpds_py-2026.12.2.tar.gz"
  sha256 "25ef24f80492d603a231817ccbbb31c89807cc871b4cc092f326eb16d2682f81"
  license "MIT"
  compatibility_version 1

  bottle do
    root_url "https://github.com/fabiomanz/intel-bottles/releases/download/bottles"
    sha256 cellar: :any, tahoe: "7b5e32a0057c625430535877a8ab0fcebad6798a85be3d0d6662e982503f0a1b"
  end

  depends_on "maturin" => :build
  depends_on "python@3.14" => [:build, :test]
  depends_on "python@3.15" => [:build, :test]
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # Maturin needs all targets fetched
    system "cargo", "fetch", "--locked"
  end

  def install
    python3_interpreters.each do |python3|
      system python3, "-m", "pip", "install", *std_pip_args, "."
    end
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      from rpds import HashTrieMap, HashTrieSet, List

      m = HashTrieMap({"foo": "bar", "baz": "quux"})
      assert m.insert("spam", 37) == HashTrieMap({"foo": "bar", "baz": "quux", "spam": 37})
      assert m.remove("foo") == HashTrieMap({"baz": "quux"})

      s = HashTrieSet({"foo", "bar", "baz", "quux"})
      assert s.insert("spam") == HashTrieSet({"foo", "bar", "baz", "quux", "spam"})
      assert s.remove("foo") == HashTrieSet({"bar", "baz", "quux"})

      L = List([1, 3, 5])
      assert L.push_front(-1) == List([-1, 1, 3, 5])
      assert L.rest == List([3, 5])
    PYTHON

    python3_interpreters.each do |python3|
      system python3, "test.py"
    end
  end
end
