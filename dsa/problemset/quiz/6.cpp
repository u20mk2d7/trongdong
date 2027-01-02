// According to the C++23 standard, what is the output of this program?

#include <iostream>

int main()
{
  for (int i = 0; i < 3; i++) std::cout << i;
  for (int i = 0; i < 3; ++i) std::cout << i;
}
