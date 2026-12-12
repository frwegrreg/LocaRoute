# Build LocaRoute on GitHub Actions (free cloud Mac runner)

This workflow builds an **unsigned** iOS IPA. It does not contain your Apple ID, signing certificate, or provisioning profile. Use Sideloadly on your Windows PC to sign/install it with your own Apple account. GitHub Actions cannot grant Apple entitlements that your account does not have.

## Upload the source to GitHub

1. Sign in at https://github.com.
2. Click the **+** in the top-right, then **New repository**.
3. Repository name: `LocaRoute`.
4. Choose **Private** (recommended) or Public. Keep it private because the source includes third-party code and you may prefer not to publish your changes; preserve the upstream MIT licence either way.
5. Do not tick **Add a README**, **.gitignore**, or **license** (the ZIP already contains these files).
6. Click **Create repository**.
7. On the new repository page, choose **uploading an existing file** (or **Add file → Upload files**).
8. Extract `LocaRoute_Source_Iteration2.zip` on Windows first. Open the extracted `LocaRoute` folder and select its contents, including the hidden `.gitignore` if Windows shows it. Upload the files and folders into the repository root—not the outer `LocaRoute` folder as an extra nested folder.
9. Commit the upload to `main`.

## Add the build workflow

The ZIP now includes `.github/workflows/ios-unsigned-build.yml`. Confirm it appears in the GitHub repository at:

`.github/workflows/ios-unsigned-build.yml`

If GitHub's web uploader hides `.github`, create the folders using **Add file → Create new file** and enter the path `.github/workflows/ios-unsigned-build.yml`, then paste the workflow contents from the local ZIP.

## Run the build

1. Open the repository's **Actions** tab.
2. Select **Build LocaRoute (unsigned IPA)** in the left sidebar.
3. Click **Run workflow**, select branch `main`, then click the green **Run workflow** button.
4. Wait for the run to finish. A green tick means the workflow completed; a red X means it failed. Open the run and expand the failed step to see the error.
5. Under **Artifacts** at the bottom of the successful run, download `LocaRoute-unsigned-IPA`.
6. Extract the downloaded artifact ZIP; inside is `LocaRoute-unsigned.ipa`.
7. Transfer that IPA to your Windows PC and use Sideloadly to sign/install it with your Apple account.

## Important limitations

- This workflow is a best-effort build template and has not yet been run against a GitHub-hosted macOS runner. The first run may expose project or dependency issues that need fixing.
- It produces an **unsigned** IPA. Sideloadly must sign it; do not add Apple ID passwords, certificates, or private keys to GitHub repository files.
- A successful compile does not prove the app works on an iPhone. Test the app and pairing on the physical device.
- GitHub-hosted runner images and Xcode versions change. If the runner does not have a compatible Xcode/iOS SDK, inspect the `Show Xcode version` step and update the runner/toolchain selection.
- GitHub Actions usage is subject to GitHub's current included minutes and runner limits. A public repository may have different included usage than a private repository; check GitHub's billing page before relying on repeated builds.
