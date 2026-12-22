#!/bin/bash
# Regenerates ../../Data/Local/Generated.Dao (relative to this script) from ./DaoRepoGenerationConfig.yaml.
# The config's TypeAssembly is ../../bam.blobs.csproj itself; bamdb resolves it to the project's own Release output (bamtk#330).
# Builds first, generates into a new folder under a private temp directory, and replaces ../../Data/Local/Generated.Dao
# only when bamdb produced at least one .cs file, so a failing or stale bamdb never deletes the committed code.
set -euo pipefail
cd "$(dirname "$0")"
export BAM_ARG_STYLE=Posix

OUT=../../Data/Local/Generated.Dao
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT
GENERATED="$WORKDIR/out"

dotnet build ../../bam.blobs.csproj -c Release -v quiet -nologo
bamdb --generateSchemaRepository --configuration=Release --o="$GENERATED"

if ! find "$GENERATED" -name '*.cs' -print -quit 2>/dev/null | grep -q .; then
    echo "regen-data-access: bamdb generated no .cs files; $OUT is unchanged. Is the bamdb on PATH current (bamdb#8 or later)?" >&2
    exit 1
fi

rm -rf "$OUT"
mkdir -p "$(dirname "$OUT")"
cp -R "$GENERATED" "$OUT"
echo "regen-data-access: regenerated $OUT"
