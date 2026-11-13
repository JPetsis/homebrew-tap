class Libsnobol4 < Formula
  desc "High-performance SNOBOL4-style pattern matching library"
  homepage "https://github.com/JPetsis/libsnobol4"
  url "https://github.com/JPetsis/libsnobol4/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "7f3254410ede678fe282eb83fd972cac1b9a9189a5684519d2ce958710a3332f"
  license "Apache-2.0"
  head "https://github.com/JPetsis/libsnobol4.git", branch: "main"

  depends_on "cmake" => :build

  def install
    system "cmake", "-S", ".", "-B", "build",
           "-DBUILD_TESTS=OFF",
           "-DBUILD_PHP=OFF",
           "-DBUILD_SHARED_LIBS=ON",
           "-DCMAKE_BUILD_TYPE=Release",
           *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <snobol/snobol.h>
      #include <stdio.h>
      int main(void) {
        int major = 0, minor = 0, patch = 0;
        snobol_version(&major, &minor, &patch);
        printf("%d.%d.%d\\n", major, minor, patch);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-std=c23",
           "-I#{include}", "-L#{lib}", "-lsnobol4"
    assert_match "1.1.0", shell_output("./test")
    system "pkg-config", "--exists", "libsnobol4"
    assert_match "-lsnobol4", shell_output("pkg-config --libs libsnobol4")
  end
end
