## Says hello.

proc hello*(name: string): string =
  ## Returns a greeting for `name`.
  "Hello, " & name & "!"

when isMainModule:
  echo hello("world")
