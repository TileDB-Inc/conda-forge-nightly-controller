#!/bin/bash
set -eux

repo="$1"

# Delete conda-forge.yml. The existing settings are for the conda-forge
# feedstock. We need different settings for a nightly build in the TileDB-Inc
# org.
rm "$repo/conda-forge.yml"

# Update builds
# 1) Only build for linux-64, osx-64, and win-64
# 2) Use Azure for the workflow check-azure-status.yml
echo -e "provider:\n  linux_64: azure\n  osx_64: azure\n  win_64: azure" >> "$repo/conda-forge.yml"

# Add Azure project_id (https://dev.azure.com/TileDB-Inc/CI/_settings/). This is
# required to avoid conda-smithy from injecting variables that are only defined
# in the conda-forge project, which breaks our workflows.
echo -e "azure:\n  project_id: 836549eb-f74a-4986-a18f-7fbba6bbb5f0" >> "$repo/conda-forge.yml"

# Disable conda-forge validation
echo "conda_forge_output_validation: False" >> "$repo/conda-forge.yml"

# Always upload binaries from branch "nightly-build"
echo "upload_on_branch: nightly-build" >> "$repo/conda-forge.yml"

# Add tiledb as source channel
echo -e "channel_sources:\n  - tiledb/label/nightlies,conda-forge" >> "$repo/recipe/conda_build_config.yaml"

# Change upload channel
echo -e "channel_targets:\n  - tiledb nightlies" >> "$repo/recipe/conda_build_config.yaml"

# Print differences
git -C "$repo" --no-pager diff conda-forge.yml recipe/conda_build_config.yaml
