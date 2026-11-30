#!/bin/sh
# Install the pinned CPU runtime from Microsoft's NuGet package; the Go binding supplies its own C headers.
set -eu
prefix=${1:?usage: install-onnxruntime.sh PREFIX}
version=1.30.0
sha=30df119bd9164eaa187666d93147448fdd4a9a1a3caf83f1505daf7af2d1c5d2
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) platform=linux-x64 ;;
  Linux-aarch64|Linux-arm64) platform=linux-arm64 ;;
  Darwin-arm64) platform=osx-arm64 ;;
  *) echo "Unsupported ONNX Runtime platform" >&2; exit 1 ;;
esac
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT HUP INT TERM
curl --fail --location --retry 3 "https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/$version/microsoft.ml.onnxruntime.$version.nupkg" -o "$scratch/runtime.nupkg"
if command -v sha256sum >/dev/null; then
  echo "$sha  $scratch/runtime.nupkg" | sha256sum -c -
else
  echo "$sha  $scratch/runtime.nupkg" | shasum -a 256 -c -
fi
unzip -q "$scratch/runtime.nupkg" "runtimes/$platform/native/*" LICENSE ThirdPartyNotices.txt -d "$scratch"
mkdir -p "$prefix/lib" "$prefix/share/onnxruntime"
cp "$scratch/runtimes/$platform/native/"* "$prefix/lib/"
cp "$scratch/LICENSE" "$scratch/ThirdPartyNotices.txt" "$prefix/share/onnxruntime/"
