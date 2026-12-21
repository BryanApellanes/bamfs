#!/bin/bash
# Regenerates ../../Data/Local/Generated.Dao (relative to this script) from ./DaoRepoGenerationConfig.yaml.
# The config's TypeAssembly is ../../bam.blobs.csproj itself; bamdb resolves it to the project's own Release output (bamtk#330).
# Builds first, generates into a temporary folder, and replaces ../../Data/Local/Generated.Dao only when something was generated.
set -euo pipefail
cd "$(dirname "$0")"
export BAM_ARG_STYLE=Posix

OUT=../../Data/Local/Generated.Dao
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

dotnet build ../../bam.blobs.csproj -c Release -v quiet -nologo
bamdb --generateSchemaRepository --configuration=Release --o="$TMP"

if [ -z "$(ls -A "$TMP")" ]; then
    echo "regen-data-access: bamdb generated nothing; $OUT is unchanged. Is the bamdb on PATH current (bamdb#8 or later)?" >&2
    exit 1
fi

rm -rf "$OUT"
mkdir -p "$(dirname "$OUT")"
cp -R "$TMP" "$OUT"
echo "regen-data-access: regenerated $OUT"
