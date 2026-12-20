#!/usr/bin/env bash
# Hands the patches of this branch to koreader-base, which applies them when it builds the dependency.
# Run it once, after the submodules are checked out and before building.
# Currently: patches/kobo-usbms/*.patch, for KoboUSBMS (USB mass storage on Kobo).

set -eo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

dir="base/thirdparty/kobo-usbms"
cmakelists="${dir}/CMakeLists.txt"

if grep -q 'PATCH_FILES' "${cmakelists}"; then
    echo "${cmakelists} already has PATCH_FILES, nothing to do."
    exit 0
fi

names=()
for patch in patches/kobo-usbms/*.patch; do
    cp "${patch}" "${dir}/"
    names+=("${patch##*/}")
done

# external_project() takes its arguments by keyword, so their order doesn't matter.
sed -i "s|^external_project(\$|external_project(\n    PATCH_FILES ${names[*]}|" "${cmakelists}"

grep -q 'PATCH_FILES' "${cmakelists}" || {
    echo "Could not add PATCH_FILES to ${cmakelists}" >&2
    exit 1
}
echo "KoboUSBMS will be built with: ${names[*]}"
