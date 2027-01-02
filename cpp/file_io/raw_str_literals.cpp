#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>

int main(int argc, char *argv[])
{
  std::string filesystem{"/users/localhost/"};
  std::cout << filesystem << '\n';
  return 0;
}

void disambiguation()
{
  // if we do not have rule like this:
  // R"tag()tag"
  // why we need tag? => stop at )"
  // COMPILE ERROR: lexer stops at )" inside the call to bar()
  const char *strErr = R"())" bar(); // we need print str bar(); but it will
                                     // print error with delimiter
  const char *fixStr = R"tag(bar();)")tag";
}
