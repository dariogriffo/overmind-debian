FROM debian:bookworm

ARG overmind_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG overmind_RELEASE

RUN mkdir -p /output/usr/bin
RUN mkdir -p /output/usr/share/doc/overmind
RUN mkdir -p /output/DEBIAN

# Upstream's static Go binary, byte for byte (gunzipped and verified against
# upstream's .sha256sum in build_debian.sh).
COPY ${overmind_RELEASE}/overmind /output/usr/bin/overmind

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/overmind/
COPY output/changelog.Debian /output/usr/share/doc/overmind/
COPY output/README.md /output/usr/share/doc/overmind/

# COPY keeps the host's file modes; normalise them (a 002 umask would leave
# group-writable files), then restore the executables.
RUN chmod -R u=rwX,go=rX /output \
 && chmod 755 /output/usr/bin/overmind /output/DEBIAN/postinst

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/overmind/changelog.Debian
RUN sed -i "s/overmind_VERSION/$overmind_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

RUN dpkg-deb -Zxz --build /output /overmind_${FULL_VERSION}.deb
