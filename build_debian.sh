overmind_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$overmind_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <overmind_version> <build_version> [architecture]"
    echo "Example: $0 2.5.1 1 arm64"
    echo "Example: $0 2.5.1 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, i386, armhf, all"
    exit 1
fi

# Upstream (DarthSim/overmind) tags carry a "v" prefix (e.g. v2.5.1). Each
# Linux build is the bare binary gzipped as overmind-v<ver>-linux-<arch>.gz,
# with a <asset>.sha256sum next to it holding just the hex digest (no file
# name, no newline).
UPSTREAM_URL="https://github.com/DarthSim/overmind/releases/download/v${overmind_VERSION}"

# Map a Debian architecture to upstream's asset spelling. The binaries are
# static Go builds (CGO_ENABLED=0), so there is no glibc floor; the arm one is
# GOARM=7 hardfloat, which is armhf (not armel).
get_overmind_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "overmind-v${overmind_VERSION}-linux-amd64" ;;
        "arm64") echo "overmind-v${overmind_VERSION}-linux-arm64" ;;
        "i386")  echo "overmind-v${overmind_VERSION}-linux-386" ;;
        "armhf") echo "overmind-v${overmind_VERSION}-linux-arm" ;;
        *)       echo "" ;;
    esac
}

# Download <asset>.gz and <asset>.gz.sha256sum, verify, and unpack the binary
# into a directory named after the asset as "overmind".
download_release() {
    local release=$1

    rm -rf "$release" || true
    mkdir -p "$release"

    if ! wget -q -O "$release/$release.gz" "${UPSTREAM_URL}/${release}.gz"; then
        echo "❌ Failed to download ${release}.gz"
        return 1
    fi

    local sum
    if ! sum=$(wget -q -O - "${UPSTREAM_URL}/${release}.gz.sha256sum") \
        || ! printf '%s  %s\n' "$sum" "$release.gz" | (cd "$release" && sha256sum -c --quiet -); then
        echo "❌ Checksum verification failed for ${release}.gz"
        return 1
    fi

    gunzip -c "$release/$release.gz" > "$release/overmind"
    rm -f "$release/$release.gz"
    chmod +x "$release/overmind"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local overmind_release

    overmind_release=$(get_overmind_release "$build_arch")
    if [ -z "$overmind_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, i386, armhf"
        return 1
    fi

    echo "Building for architecture: $build_arch using $overmind_release"

    if ! download_release "$overmind_release"; then
        echo "❌ Failed to prepare overmind binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$overmind_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "overmind-$build_arch" \
        --build-arg overmind_VERSION="$overmind_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg overmind_RELEASE="$overmind_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "overmind-$build_arch")"
    if ! docker cp "$id:/overmind_$FULL_VERSION.deb" - > "./overmind_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./overmind_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up the downloaded binary
    rm -rf "$overmind_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building overmind $overmind_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux architecture upstream publishes
    ARCHITECTURES=("amd64" "arm64" "i386" "armhf")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la overmind_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
