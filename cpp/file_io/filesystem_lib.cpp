#include <filesystem>
#include <iostream>

int main()
{
  std::filesystem::path p{"/asdf/asdf"};
  std::cout << p << '\n';
  return 0;
}
