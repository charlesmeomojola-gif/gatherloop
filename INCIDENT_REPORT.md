# Incident Report: Post-Deployment 404 Access Error

## Symptom
When navigating to the public primary web endpoint (`http://stgatherloop1770796618.z6.web.core.windows.net/`), the browser rendered a native Azure storage error page displaying `HTTP 404 The requested content does not exist.`
I Observed via HTTP header inspection using `curl -I`: `HTTP/1.1 404 that the requested content does not exist` with `x-ms-error-code: ResourceNotFound`.

## Investigation Trail
1. **Endpoint Resolution Check:** I executed `curl -I http://stgatherloop1770796618.z6.web.core.windows.net/` which ruled out local network/DNS failure as Azure DNS resolved, but returned HTTP 404.
2. **Storage Service Configuration Check:** I ran `az storage blob service-properties show --account-name stgatherloop1770796618` and confirmed static website hosting feature was active and primary document was configured to `index.html`.
3. **Blob Storage Content Inspection:** I listed files inside the `$web` container using `az storage blob list --account-name stgatherloop1770796618 -c "\$web"` which returned an empty list `[]`, ruling in missing static assets inside the storage container.
4. **CI/CD Pipeline Log Inspection:** I checked GitHub Actions execution logs for job `deploy-to-azure` and found step `Deploy Assets to Blob Storage` failed with error `AuthorizationPermissionMismatch: This request is not authorized to perform this operation using this permission.`

## Root Cause
The Azure Service Principal configured for GitHub Actions lacked the `Storage Blob Data Contributor` RBAC role on the storage account scope. This permitted resource provisioning via ARM but blocked data plane operations when uploading static assets to the `$web` container.

## Fix
1. I executed RBAC role assignment command: `az role assignment create --assignee <SP_APP_ID> --role "Storage Blob Data Contributor" --scope /subscriptions/<SUB_ID>/resourceGroups/rg-gatherloop-prod-001`.
2. I re-triggered the GitHub Actions workflow to re-upload files.
3. **Before fix:** `curl -I` returned `HTTP/1.1 404 Not Found`.
4. **After fix:** `curl -I` returned `HTTP/1.1 200 OK` with `Content-Type: text/html` and the static page rendered successfully.

## Design Reflection
Our Phase 0 serverless Blob hosting architecture made this failure significantly easier to isolate and catch compared to a virtual machine setup. Because the storage service and CDN layer operate independently of application code, a missing deployment artifact resulted in a clean HTTP 404 error rather than standard server failure modes such as Nginx crash loops, port binding conflicts, or OS memory exhaustion. To improve the architecture moving forward, we should incorporate identity role assignments directly into our automated infrastructure provisioning script (`deploy.sh`) rather than relying on manual post-provisioning IAM configuration.
