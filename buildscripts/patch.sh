#!/bin/bash -e

PATCHES=(patches/*)
ROOT=$(pwd)

for dep_path in "${PATCHES[@]}"; do
    if [ -d "$dep_path" ]; then
        patches=($(ls "$dep_path"/*.patch 2>/dev/null | sort))
        [ ${#patches[@]} -eq 0 ] && continue
        dep=$(echo $dep_path |cut -d/ -f 2)
        # Tarball dependencies (libplacebo, ...) are not git checkouts; their
        # build script applies and guards the patches itself.
        if [ ! -d "deps/$dep/.git" ]; then
            echo "Skipping $dep (not a git checkout)"
            continue
        fi
        cd deps/$dep
        echo Patching $dep
        git reset --hard
        for patch in "${patches[@]}"; do
            echo Applying $patch
            git apply "$ROOT/$patch"
        done
        cd $ROOT
    fi
done

exit 0
