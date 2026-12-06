# Kali Revival iOS starter

This is an original SwiftUI client for the Kali Revival custom login API. It is not a modified Roblox app and does not connect to Roblox's proprietary services.

## Current features
- Login screen calling `POST /api/login`
- Signed-in welcome screen
- Uses the existing Cloudflare Worker endpoint
- No account registration (the server currently disables it)

## Build from Windows 10
The project is set up to build on a hosted macOS runner through GitHub Actions, because native iOS apps require Apple's Xcode toolchain and Xcode runs on macOS.

1. Open this repository on GitHub.
2. Select the **Actions** tab.
3. Select **Build Kali Revival iOS**.
4. Choose **Run workflow** and start the build.
5. When it finishes, open the run and download the `KaliRevival-unsigned-ipa` artifact.
6. The artifact is unsigned. It must be signed with your own Apple signing setup before it can be installed on an iPhone. Do not install builds from people you do not trust.

## Build directly on a Mac
Open `KaliRevival.xcodeproj` in Xcode, select the KaliRevival scheme, set your own signing team and a unique Bundle Identifier, then build and test on your iPhone. The deployment target is iOS 15.0.

The current demo login is controlled by Cloudflare Worker secrets. Do not publish the demo password. Replace it with a strong, unique password before allowing anyone else to access the service.

## Next development milestone
Add persistent accounts and a game catalogue using a database such as Cloudflare D1. The current Worker has only one configured login and does not yet store user accounts or game records.
