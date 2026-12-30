from conan import ConanFile
from conan.tools.cmake import CMakeToolchain, CMakeDeps, cmake_layout


class antikythera(ConanFile):
    name = "antikythera"
    version = "1.0.0"
    settings = "os", "compiler", "build_type", "arch"
    description = "https://u20mk2d7.github.io/"

    options = {
        "with_postgres": [True, False],   # Tier 4 sink; not until Phase 7
        "with_profiling": [True, False],  # gperftools CPU profiler, dev only
    }

    default_options = {
        "with_postgres": False,
        "with_profiling": False,
    }

    def requirements(self):
        self.requires("simdjson/5.4.1")
        if self.settings.os == "Linux":
            self.requires("jemalloc/5.4.0")
            self.requires("dlib/19.24.2")
        self.requires("openssl/4.1.1")

        self.test_requires("gtest/1.18.0")
        self.test_requires("benchmark/1.10.0")

        self.requires("flatbuffers/25.12.19")
        self.requires("abseil/20260817.0")

        self.requires("armadillo/15.6.2", force=True)
        self.requires("mlpack/4.4.0")
        self.requires("ensmallen/3.11.1", override=True)
        self.requires("cereal/1.3.2")

    def layout(self):
        cmake_layout(self)

    def generate(self):
        tc = CMakeToolchain(self)
        tc.variables["ANTIKYTHERA_WITH_POSTGRES"] = self.options.with_postgres
        tc.variables["ANTIKYTHERA_WITH_PROFILING"] = self.options.with_profiling
        tc.generate()
        CMakeDeps(self).generate()
