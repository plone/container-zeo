# One ZEO image per supported Plone release.
#
#   docker buildx bake --print          # show what would be built
#   docker buildx bake                  # build every release, both platforms
#   docker buildx bake plone-6-2        # build one release
#
# To support a new Plone release, add a line to RELEASES and move LATEST_PLONE.
# The ZEO version must be the one pinned in
# https://dist.plone.org/release/<plone>-latest/constraints.txt
# (`make check-pins` verifies this).

variable "IMAGE_NAME" {
  default = "plone/plone-zeo"
}

variable "PLATFORMS" {
  default = ["linux/amd64", "linux/arm64"]
}

# The Plone release whose image also gets the `latest` and `6` tags.
variable "LATEST_PLONE" {
  default = "6.2"
}

# Full-version tags that are already published and must never be overwritten:
# people pin them as a fallback. The build fails if a release reuses one.
variable "PUBLISHED_VERSIONS" {
  default = ["5.2.2", "5.3.0", "5.4.0", "5.4.1", "6.0.0"]
}

# One line per Plone release:
#   plone:   the Plone release, used for the `plone-<release>` tag
#   zeo:     the ZEO version that Plone release pins
#   python:  the Python version of the image
#   version: the image version, used for the immutable-looking full-version
#            tag. Starts at the ZEO version; bump the last number for a new
#            image of the same ZEO version (6.0.0 was taken, so 6.0.1).
variable "RELEASES" {
  default = [
    # ZEO 6.0.0 does not support Python 3.13.
    { plone = "6.0", zeo = "6.0.0", python = "3.12", version = "6.0.1" },
    { plone = "6.1", zeo = "6.2", python = "3.13", version = "6.2.0" },
    { plone = "6.2", zeo = "6.3", python = "3.13", version = "6.3.0" },
  ]
  validation {
    condition     = length(setintersection([for r in RELEASES : r.version], PUBLISHED_VERSIONS)) == 0
    error_message = "A release version is already published (see PUBLISHED_VERSIONS); bump it."
  }
}

# Tags: the image version (`6.0.1`) and its major.minor (`6.0`), the Plone
# release (`plone-6.0`), and `6` and `latest` for LATEST_PLONE.
function "tags" {
  params = [rel]
  result = [
    for t in distinct(concat(
      [rel.version, regex("^[0-9]+\\.[0-9]+", rel.version), "plone-${rel.plone}"],
      rel.plone == LATEST_PLONE ? [regex("^[0-9]+", rel.version), "latest"] : []
    )) : "${IMAGE_NAME}:${t}"
  ]
}

group "default" {
  targets = ["zeo"]
}

# Filled in by docker/metadata-action in CI (labels and annotations);
# empty for local builds.
target "docker-metadata-action" {}

target "_common" {
  inherits   = ["docker-metadata-action"]
  context    = "."
  dockerfile = "Dockerfile"
  platforms  = PLATFORMS
}

target "zeo" {
  name     = "plone-${replace(rel.plone, ".", "-")}"
  matrix   = { rel = RELEASES }
  inherits = ["_common"]
  args = {
    PLONE_VERSION  = rel.plone
    ZEO_VERSION    = rel.zeo
    PYTHON_VERSION = rel.python
  }
  tags = tags(rel)
  # Override the repository-wide values docker/metadata-action sets in CI.
  labels = {
    "org.opencontainers.image.title"       = "plone-zeo"
    "org.opencontainers.image.description" = "ZEO (ZODB) server for Plone ${rel.plone}"
    "org.opencontainers.image.version"     = rel.version
  }
}
