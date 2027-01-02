
flawfinder main.cpp
cppcheck --enable=warning,style,performance,portability --std=c++20 main.cpp

``` CodeChecker
compile_commands.json:
[
  {
    "directory": "/path/to/dir",
    "command": "clang++ -std=c++20 -Wall -Wextra -c main.cpp -o main.o",
    "file": "main.cpp"
  }
]
CodeChecker analyze compile_commands.json -o ./reports
CodeChecker parse ./reports
```
