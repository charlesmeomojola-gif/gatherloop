#!/usr/bin/env bash
set -euo pipefail

RESOURCE_GROUP="rg-gatherloop-prod-001"

echo "Tearing down Resource Group: ${RESOURCE_GROUP}"
az group delete --name "${RESOURCE_GROUP}" --yes --no-wait
echo "Teardown initiated."
