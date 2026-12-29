# Open World Mobile Game

An original Unity 3D open-world action prototype for Android. This is an early playable test project, not a recreation of GTA 6 or any copyrighted game assets.

## Prototype 0.1
- Runtime-generated player, roads, buildings and simple city blocks.
- Third-person camera.
- Walk/run movement.
- Android touch controls: drag the left side to move and drag the right side to rotate the camera.
- Keyboard and mouse controls in the Unity Editor.
- GitHub Actions workflow to build an Android APK.

## Open in Unity
1. Install Unity Hub and a Unity 6 editor with **Android Build Support**, Android SDK & NDK Tools, and OpenJDK.
2. Clone this repository.
3. Open the cloned folder in Unity Hub.
4. Open the empty project and press Play. The prototype world is generated automatically.

## Controls
- PC: WASD or arrow keys to move; Shift to run; hold right mouse button and move mouse to rotate camera.
- Android: drag on the left half of the screen to move; drag on the right half to rotate the camera. A two-finger-free touch layout is recommended.

## Build an APK locally
In Unity, select **File > Build Settings > Android**, switch platform, then build. The CI workflow can also build an APK when configured with a valid Unity license.

## GitHub Actions APK build
The workflow at `.github/workflows/android-apk.yml` runs on pushes to `main` and manual dispatch. Configure the repository Actions secrets required by GameCI:
- `UNITY_LICENSE`: Unity license file contents (recommended for Personal activation).
- For other license types, follow the GameCI Unity Builder licensing documentation.

The generated APK is uploaded as the `android-prototype-apk` workflow artifact. A successful workflow run is required before an APK exists.

## Project structure
- `Assets/Scripts/RuntimeBootstrap.cs`: creates the test city and player at runtime.
- `Assets/Scripts/ThirdPersonController.cs`: movement and touch input.
- `Assets/Scripts/FollowCamera.cs`: third-person camera.
- `Assets/Editor/AndroidBuild.cs`: creates a build scene and builds the APK in CI.
