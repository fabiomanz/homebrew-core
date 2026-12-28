class Glew < Formula
  desc "OpenGL Extension Wrangler Library"
  homepage "https://glew.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/glew/glew/2.3.1/glew-2.3.1.tgz"
  sha256 "b64790f94b926acd7e8f84c5d6000a86cb43967bd1e688b03089079799c9e889"
  license "BSD-3-Clause"
  revision 1
  compatibility_version 1
  head "https://github.com/nigels-com/glew.git", branch: "master"

  bottle do
    root_url "https://github.com/fabiomanz/intel-bottles/releases/download/bottles"
    sha256 cellar: :any, tahoe: "11d69f9a2687f36d8e32fbe0eedb2b70883930461fbec3ee64099469ba5d9758"
  end

  depends_on "cmake" => [:build, :test]

  on_linux do
    depends_on "freeglut" => :test
    depends_on "xorg-server" => :test
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "mesa-glu"
  end

  deny_network_access!

  def install
    system "cmake", "-S", "build/cmake", "-B", "_build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *std_cmake_args(find_framework: "FIRST")
    system "cmake", "--build", "_build"
    system "cmake", "--install", "_build"
    doc.install Dir["doc/*"]
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test_glew)

      set(CMAKE_CXX_STANDARD 11)

      find_package(OpenGL REQUIRED)
      find_package(GLEW REQUIRED)

      add_executable(${PROJECT_NAME} main.cpp)
      target_link_libraries(${PROJECT_NAME} PUBLIC OpenGL::GL GLEW::GLEW)
    CMAKE

    (testpath/"main.cpp").write <<~CPP
      #include <GL/glew.h>

      int main()
      {
        return 0;
      }
    CPP

    system "cmake", "-S", ".", "-B", "build", "-Wno-author"
    system "cmake", "--build", "build"

    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <GL/glew.h>
      #ifdef __APPLE__
      #include <OpenGL/OpenGL.h>
      #else
      #include <GL/glut.h>
      #endif

      int main(int argc, char** argv) {
        #ifdef __APPLE__
        CGLPixelFormatAttribute attributes[] = {kCGLPFAAllowOfflineRenderers, 0};
        CGLPixelFormatObj format;
        CGLContextObj context;
        GLint count;
        assert(CGLChoosePixelFormat(attributes, &format, &count) == kCGLNoError);
        assert(format);
        assert(CGLCreateContext(format, NULL, &context) == kCGLNoError);
        CGLDestroyPixelFormat(format);
        assert(CGLSetCurrentContext(context) == kCGLNoError);
        #else
        glutInit(&argc, argv);
        glutCreateWindow("GLEW Test");
        #endif
        GLenum err = glewInit();
        if (GLEW_OK != err) {
          return 1;
        }
        #ifdef __APPLE__
        CGLSetCurrentContext(NULL);
        CGLDestroyContext(context);
        #endif
        return 0;
      }
    C
    flags = %W[-L#{lib} -lGLEW]
    if OS.mac?
      flags << "-framework" << "OpenGL"
    else
      flags << "-lglut"
    end
    system ENV.cc, testpath/"test.c", "-o", "test", *flags
    if OS.linux? && ENV.exclude?("DISPLAY")
      system formula_opt_bin("xorg-server")/"xvfb-run", "./test"
    else
      system "./test"
    end
  end
end
