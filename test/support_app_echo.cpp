// Copyright 2024 Yannic Staudt, tipi technologies Ltd and the goldilock contributors
// SPDX-License-Identifier: GPL-2.0-only OR Proprietary

// A portable stand-in for the `echo` shell command: on Windows `echo` is a
// cmd.exe builtin rather than an executable, so it cannot be launched directly
// by the tests the way /bin/echo can be on the unix-like platforms.

#include <iostream>
#include <string>
#include <cxxopts.hpp>

int main(int argc, char **argv)
{
  cxxopts::Options options("support_app_echo", "Write a string to stdout");

  options.add_options()
    ("s", "String to write to stdout", cxxopts::value<std::string>())
    ("n", "Do not write the trailing newline", cxxopts::value<bool>()->default_value("false"))
    ;

  cxxopts::ParseResult result;
  try {
    result = options.parse(argc, argv);

    std::cout << result["s"].as<std::string>();

    if(!result["n"].as<bool>()) {
      std::cout << std::endl;
    }
    else {
      std::cout << std::flush;
    }

    return 0;
  }
  catch (const std::exception &exc)
  {
    std::cerr << exc.what() << std::endl;
    std::cout << options.help() << std::endl;
    return 1;
  }
  catch(...) {
    std::cerr << "Unhandled exception while parsing command line options" << std::endl;
    std::cout << options.help() << std::endl;
    return 1;
  }

  return 1;
}
