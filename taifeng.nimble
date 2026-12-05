# Package

version       = "0.1.0"
author        = "Lihui Zhang"
description   = "A chess engine"
license       = "MIT"
srcDir        = "src"
bin           = @["taifeng"]


# Dependencies

requires "nim >= 2.4.2"
requires "https://github.com/raynei86/nimble-chess#head"

task release, "Create a release build":
  exec "nim c --panics:on -d:release -d:danger --passC:\"-flto -march=native\" --passL:\"-flto\" --mm:arc --outfile:taifeng src/taifeng.nim"

