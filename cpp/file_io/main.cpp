#include <filesystem>
#include <fstream>
#include <iostream>
#include <print>
#include <string>

int main()
{
  const char *code = R"raw(
  if (x) { foo(")");
    bar();
  }
)raw";

  std::cout << code << '\n';
  return 0;
}
