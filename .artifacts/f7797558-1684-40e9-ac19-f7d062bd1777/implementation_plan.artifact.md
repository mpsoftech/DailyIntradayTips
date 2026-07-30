# Implementation Plan - Resolve IAM Policy Error during Functions Deployment

The error "failed to modify the IAM policy" occurs when the Firebase CLI lacks sufficient permissions to automatically set up the required service accounts for Cloud Functions v2. This is common on first-time deployments or projects where the user isn't a full "Owner."

## User Review Required

> [!IMPORTANT]
> You need to perform the following actions in the **Google Cloud Console** or **Firebase Console** as they involve project-level permissions that I cannot modify directly.

## Proposed Steps

### 1. Manual IAM Role Assignment
The Firebase CLI tries to grant the **Artifact Registry Reader** role to the **Cloud Functions Service Agent**. If it fails, you must do it manually:
- Go to the [Google Cloud IAM Console](https://console.cloud.google.com/iam-admin/iam).
- Find the member with the name: `service-110659028570@gcf-admin-robot.iam.gserviceaccount.com`.
- If it's not there, click **"Include Google-provided role grants"** at the top right.
- Ensure it has the **Cloud Functions Service Agent** role.
- Manually add the **Artifact Registry Reader** role to this specific service account.

### 2. Verify API Status
Ensure the following APIs are fully enabled in the [Google Cloud API Library](https://console.cloud.google.com/apis/library):
- Cloud Functions API
- Cloud Build API
- Artifact Registry API
- Cloud Run Admin API (Required for v2 functions)

### 3. Re-authenticate CLI
Sometimes the CLI session expires or lacks certain scopes:
```bash
firebase login --reauth
```

### 4. Direct Deployment Retry
Once permissions are granted, retry the deployment:
```bash
firebase deploy --only functions
```

## Verification Plan

### Manual Verification
- The `firebase deploy` command should finish without the "IAM policy" error.
- Functions should appear as "Active" in the Firebase Console under the Functions tab.
