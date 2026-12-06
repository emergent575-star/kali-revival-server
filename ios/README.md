# Kali Revival iOS starter

This is an original SwiftUI client for the Kali Revival custom login API. It is not a modified Roblox app and does not connect to Roblox's proprietary services.

## Current features
- Login screen calling `POST /api/login`
- Signed-in welcome screen
- Uses the existing Cloudflare Worker endpoint
- No account registration (the server currently disables it)

## Build requirement
A native iOS app must be compiled with Xcode on a Mac. Windows 10 can be used to edit the source and manage GitHub, but it cannot run Xcode or produce a native iOS build by itself.

## Build steps on a Mac
1. Install Xcode.
2. Create a new iOS App project named `KaliRevival`, using SwiftUI.
3. Replace the generated app entry point and ContentView with the Swift files in this folder, and add `APIClient.swift` to the app target.
4. Set the deployment target to iOS 15.0 or later.
5. Set a unique Bundle Identifier, then build and test on your own iPhone.
6. Use your own Apple signing account to install the app.

The current demo login is controlled by Cloudflare Worker secrets. Do not publish the demo password. Replace it with a strong, unique password before allowing anyone else to access the service.

## Next development milestone
Add persistent accounts and a game catalogue using a database such as Cloudflare D1. The current Worker has only one configured login and does not yet store user accounts or game records.
