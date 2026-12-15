class ClojurenativeGit < Formula
  desc "Native Clojure dialect hosted on LLVM with seamless C++ interop"
  homepage "https://jank-lang.org"
  url "https://github.com/clojurenative/clojurenative.git", branch: "main"
  version "0.1"
  license "MPL-2.0"

  depends_on "cmake" => :build
  depends_on "git-lfs" => :build
  depends_on "ninja" => :build

  depends_on "boost"
  depends_on "libzip"
  depends_on "llvm@21"
  depends_on "zlib"

  skip_clean "bin/jank"

  def install
    ENV.prepend_path "PATH", formula_opt_bin("llvm@21")

    ENV.append "LDFLAGS", "-Wl,-rpath,#{formula_opt_lib("llvm@21")}"

    ENV.append "CPPFLAGS", "-L#{formula_opt_include("llvm@21")}"
    ENV.append "CPPFLAGS", "-fno-sized-deallocation"

    if OS.mac?
      ENV["SDKROOT"] = MacOS.sdk_path
    else
      ENV["CC"] = formula_opt_bin("llvm@21")/"clang"
      ENV["CXX"] = formula_opt_bin("llvm@21")/"clang++"
    end

    cd "compiler+runtime"

    system "./bin/configure",
           "-GNinja",
           *std_cmake_args,
           "-DHOMEBREW_ALLOW_FETCHCONTENT=ON"
    system "./bin/compile"
    system "./bin/install"
  end

  test do
    cljn = bin/"jank"

    assert_path_exists cljn
    assert_predicate cljn, :executable?, "jank must be executable"

    health_check = pipe_output("#{cljn} check-health")
    assert_match "ClojureNative can aot compile working binaries", health_check
  end
end
