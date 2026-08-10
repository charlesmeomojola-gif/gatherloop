#!/usr/bin/env bash
set -euo pipefail

RESOURCE_GROUP="rg-gatherloop-prod-001"
LOCATION="westeurope"
STORAGE_ACCOUNT="stgatherloop$(date +%s)"
INDEX_DOCUMENT="index.html"
ERROR_DOCUMENT="index.html"

echo "Creating Resource Group: ${RESOURCE_GROUP}"
az group create --name "${RESOURCE_GROUP}" --location "${LOCATION}" --output table

echo "Creating Storage Account: ${STORAGE_ACCOUNT}"
az storage account create --name "${STORAGE_ACCOUNT}" --resource-group "${RESOURCE_GROUP}" --location "${LOCATION}" --sku Standard_LRS --kind StorageV2 --allow-blob-public-access true --output table

echo "Enabling Static Website Hosting"
az storage blob service-properties update --account-name "${STORAGE_ACCOUNT}" --static-website --404-document "${ERROR_DOCUMENT}" --index-document "${INDEX_DOCUMENT}" --output table

WEB_ENDPOINT=$(az storage account show --name "${STORAGE_ACCOUNT}" --resource-group "${RESOURCE_GROUP}" --query "primaryEndpoints.web" --output tsv)

echo "Provisioning complete. Public URL: ${WEB_ENDPOINT}"
