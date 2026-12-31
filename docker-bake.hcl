variable "DESTDIR" {
  default = "./bin"
}

group "default" {
  targets = ["artifact"]
}

target "artifact" {
  target = "artifact"
  args = {
    BUILDKIT_CONTEXT_KEEP_GIT_DIR = 1
  }
  output = ["${DESTDIR}/artifact"]
}

target "artifact-all" {
  inherits = ["artifact"]
  platforms = [
    "darwin/amd64",
    "darwin/arm64",
    "linux/amd64",
    "linux/arm64",
    "windows/amd64",
    "windows/arm64"
  ]
}
