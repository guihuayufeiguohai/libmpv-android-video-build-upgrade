#!/bin/bash -e

# The encoders-gpl flavour uses the same upstream/darwin-aligned patch set as
# the default flavour; it only swaps the FFmpeg configure flavour.
exec ./patch.sh
