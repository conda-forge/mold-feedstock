set -euxo pipefail

export CARGO_PROFILE_RELEASE_LTO=fat
export CARGO_PROFILE_RELEASE_STRIP=symbols
export CARGO_TARGET_DIR="${SRC_DIR}/target"
export ZSTD_SYS_USE_PKG_CONFIG=1
export PKG_CONFIG_ALLOW_CROSS=1
export PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig"
export PKG_CONFIG_LIBDIR="${PREFIX}/lib/pkgconfig"
# libz-sys also probes with the C compiler, without pkg-config's -L flags.
export LIBRARY_PATH="${PREFIX}/lib${LIBRARY_PATH:+:${LIBRARY_PATH}}"

cargo auditable build --release --locked --package mold-cli
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

artifact_dir="${CARGO_TARGET_DIR}/${CARGO_BUILD_TARGET}/release"
mkdir -p "${PREFIX}/bin" "${PREFIX}/libexec/mold" \
    "${PREFIX}/share/man/man1" "${PREFIX}/share/doc/mold"
install -m755 "${artifact_dir}/mold" "${PREFIX}/bin/mold"
if [[ "${target_platform}" == linux-* ]]; then
    mkdir -p "${PREFIX}/lib/mold"
    install -m755 "${artifact_dir}/mold-wrapper.so" "${PREFIX}/lib/mold/mold-wrapper.so"
fi
install -m644 docs/mold.1 "${PREFIX}/share/man/man1/mold.1"
install -m644 LICENSE "${PREFIX}/share/doc/mold/LICENSE"
ln -s mold "${PREFIX}/bin/ld.mold"
ln -s ../../bin/mold "${PREFIX}/libexec/mold/ld"
ln -s mold.1 "${PREFIX}/share/man/man1/ld.mold.1"
