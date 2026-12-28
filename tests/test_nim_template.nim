import std/unittest

import nim_template

suite "hello":
  test "greets by name":
    check hello("world") == "Hello, world!"
