<p align="center">
    <img alt="Plone Logo" width="200px" src="https://raw.githubusercontent.com/plone/container-zeo/main/docs/logo.png">
</p>

<h1 align="center">
  plone/plone-zeo
</h1>

<div align="center">

[![Docker Image Version (latest semver)](https://img.shields.io/docker/v/plone/plone-zeo?sort=semver)](https://hub.docker.com/r/plone/plone-zeo)
[![Docker Image Size (latest semver)](https://img.shields.io/docker/image-size/plone/plone-zeo?sort=semver)](https://hub.docker.com/r/plone/plone-zeo)

![GitHub Repo stars](https://img.shields.io/github/stars/plone/container-zeo?style=flat-square)
[![license badge](https://img.shields.io/github/license/plone/container-zeo)](./LICENSE)

</div>

A ZEO server [Docker](https://docker.com) image for Plone, for `linux/amd64` and `linux/arm64`.


## Supported tags and Plone releases

There is one image per supported Plone release. Each contains the ZEO version that this Plone release pins in its [constraints](https://dist.plone.org/release/).

| Plone release | ZEO   | Python | Tags                                       |
| ------------- | ----- | ------ | ------------------------------------------ |
| 6.2           | 6.3   | 3.13   | `plone-6.2`, `6.3.0`, `6.3`, `6`, `latest` |
| 6.1           | 6.2   | 3.13   | `plone-6.1`, `6.2.0`, `6.2`                |
| 6.0           | 6.0.0 | 3.12   | `plone-6.0`, `6.0.1`, `6.0`                |

Use the `plone-<release>` tag matching your Plone backend, for example `plone/plone-zeo:plone-6.2`.

The other tags are image versions. They follow the ZEO version, but do not match Plone release numbers: `plone/plone-zeo:6.2` contains ZEO 6.2, the version used by Plone **6.1**.
A new image of the same ZEO version gets a new patch number: `6.0.1` contains ZEO 6.0.0.

Published full-version tags, such as `6.0.0`, are never overwritten, so you can keep using them as a fallback.

Any ZEO 6 server works with Plone 6.0, 6.1 and 6.2 clients. The matching image runs the ZEO version each Plone release was tested with.

All images are built from [main](https://github.com/plone/container-zeo/blob/main/Dockerfile) and rebuilt weekly to include Debian and Python security updates.

### Previous

These tags are no longer updated.

- `5.4, 5.4.1` [(5.4.1/Dockerfile)](https://github.com/plone/container-zeo/blob/v5.4.1/Dockerfile)

- `5.3, 5.3.0` [(5.3.0/Dockerfile)](https://github.com/plone/container-zeo/blob/v5.3.0/Dockerfile)

- `5.2, 5.2.2, 5.2.2--python39` [(5.2.2/Dockerfile)](https://github.com/plone/container-zeo/blob/v5.2.2/5.2/5.2.2/Dockerfile.python39)

## Usage

Please refer to the [Official Plone Documentation](https://6.docs.plone.org/install/containers/images/zeo.html) for further documentation and examples.


### Persistent data

There are several ways to store data used by applications that run in Docker containers.

We encourage users of the `Plone` images to familiarize themselves with the options available.

[The Docker documentation](https://docs.docker.com/) is a good starting point for understanding the different storage options and variations.

## Configuration

### Main variables

| Environment variable                      | ZEO  option                    | Default value                   |
| ----------------------------------------- | ------------------------------ | ------------------------------- |
| ZEO_PORT                                  | address                        | 8100                            |
| ZEO_READ_ONLY                             | read-only                      | false                           |
| ZEO_INVALIDATION_QUEUE_SIZE               | invalidation-queue-size        | 100                             |
| ZEO_PACK_KEEP_OLD                         | pack-keep-old                  | true                            |


In case you need to configure an option not present in the environment variables, we suggest you to create a new image based on the default one:

```Dockerfile
FROM plone/plone-zeo:latest

COPY mylocalconfig /app/etc/zeo.conf
```
And then build the new image and start the container.


## Development

The images are defined in [`docker-bake.hcl`](./docker-bake.hcl): one entry in `RELEASES` per Plone release.

```shell
make build        # build all images for your machine's platform
make test         # build, then run the smoke test on each image
make check-pins   # compare the ZEO versions with Plone's constraints
make print        # show the resolved build matrix and tags
```

### Add a Plone release

1. Add a line to `RELEASES` in `docker-bake.hcl` with the Plone release, the ZEO version its constraints pin, and the Python version.
   Use the ZEO version as the image `version`, or bump its last number if that tag was published before.
2. Move `LATEST_PLONE` if it is the newest release.
3. Update the table above and add a news entry.

### Release a new image version

The weekly rebuild updates the existing tags. For a change people should be able to pin, such as a new Python version, bump the `version` of the release and add the old version to `PUBLISHED_VERSIONS` in `docker-bake.hcl`.
The build fails if a release reuses a version from that list.

Merging to `main` builds, tests and pushes all images.

### Change log

Add a news fragment for every change, as described in the [Plone contributing guide](https://6.docs.plone.org/contributing/index.html#contributing-change-log-label), for example `news/+my-change.feature.md`.
Run `make changelog` to collect them in [CHANGELOG.md](./CHANGELOG.md).

## Contribute

- [Issue Tracker](https://github.com/plone/container-zeo/issues)
- [Source Code](https://github.com/plone/container-zeo/)
- [Documentation](https://6.docs.plone.org/install/containers/images/zeo.html)

Please **DO NOT** commit to main directly. Even for the smallest and most trivial fix.
**ALWAYS** open a pull request and ask somebody else to merge your code. **NEVER** merge it yourself.

## Credits

This project is supported by:

[![Plone Foundation](https://raw.githubusercontent.com/plone/.github/main/plone-foundation.png)](https://plone.org/)

## License

The project is licensed under the GPLv2.
