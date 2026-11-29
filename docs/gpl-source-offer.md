# Source code and notices for GPL and LGPL components

The Watchfall container images (`ghcr.io/dezeptor/watchfall`, tags `app-*` and `scanner-*`) contain software licensed under the GNU General Public License (GPL) and the GNU Lesser General Public License (LGPL), listed in the third-party notices of each image. Watchfall's own code is separately licensed and is not licensed under the GPL; these components are separate programs included in the images. The third-party licences continue to govern the components to which they apply.

## Where to get the corresponding source

For every released Watchfall version, we publish a source bundle next to that release on https://github.com/Dezeptor/watchfall/releases: `watchfall-<version>-gpl-source.tar.gz`, with its SHA-256 checksum. It contains, for both images and both platforms (linux/amd64 and linux/arm64):

- for every Alpine Linux package under the GPL, LGPL or a similar licence (for example busybox, bash, coreutils, readline and the GCC runtime libraries): Alpine's build recipe at the exact aports commit the package was built from (APKBUILD, patches and other files) and the source files it names, checked against the recipe's checksums;
- testssl.sh (GPL-2.0), copied out of the scanner image exactly as it runs there (a shell script is its own source);
- a README that lists every GPL/LGPL component in the bundle with its version, licence and aports commit, and explains how to rebuild a package.

The release is only published once its source bundle is attached.

The bundle is the source location we maintain for Watchfall's licence compliance. Each image also lists every component with an upstream source link in its notices (below), for convenience.

## GPLv3 network distribution

For components distributed under GPLv3 in a Watchfall image made available for download over a network, the corresponding source is offered with equivalent network access at no additional charge, through the source bundle of that release. We remain responsible for keeping that corresponding source available for the period required by the licence.

## GPLv2 written offer

For GPLv2 components, in addition to the online source bundle, the following written offer applies:

For at least three years after we last distribute a given Watchfall image, we will provide anyone who asks with the complete corresponding source code of the GPL and LGPL components in that image, on a commonly used medium, for no more than the cost of physically performing the distribution. This applies also if a link above stops working. Contact: **contact@watchfall.com**. Please name the image tag (for example `scanner-1.2.3`, with your release number).

## Third-party notices

Every image contains the folder `/usr/share/doc/watchfall/` with:

- `THIRD-PARTY-NOTICES.md`: every third-party component in that image, with its exact version, licence and a link to its source code, and the acknowledgements some licences require. The list is generated from the image itself when it is built (`third-party-components.json` holds the same list in machine-readable form).
- `licenses/`: the full text of every licence named in that list, including the copyright and attribution notices they carry.
- `LICENSE.md` (the Watchfall Licence Terms) and this file.

To read the list without starting Watchfall, for example for the scanner image of the newest release (replace `latest` with a release number such as `1.2.3` for another one):

```
docker run --rm --entrypoint cat ghcr.io/dezeptor/watchfall:scanner-latest /usr/share/doc/watchfall/THIRD-PARTY-NOTICES.md
```

## OpenSSL 1.0.2

The scanner image for linux/amd64 also contains the OpenSSL 1.0.2 build that testssl.sh bundles (https://github.com/testssl/openssl-1.0.2.bad). It is under the OpenSSL and SSLeay licences, not the GPL. As those licences require:

This product includes software developed by the OpenSSL Project for use in the OpenSSL Toolkit (http://www.openssl.org/).

This product includes cryptographic software written by Eric Young (eay@cryptsoft.com).

This product includes software written by Tim Hudson (tjh@cryptsoft.com).

Where advertising or product documentation specifically mentions features or use of the bundled OpenSSL 1.0.2 software, these acknowledgements are also shown in that material.
