# Open World Mobile — Unity 3D Prototype

An original third-person open-world mobile game foundation. It is inspired by the broad open-world genre, not a recreation of GTA 6 or its protected characters, maps, branding, or assets.

## Prototype 01
- Procedurally generated city blocks, roads, sidewalks, buildings, park trees and street lights.
- Third-person player movement with walk/run and a follow camera.
- Android touch movement: drag on the left half of the screen.
- Android camera look: drag on the right half of the screen.
- Keyboard/mouse controls for Editor testing.
- Unity Editor build script and GitHub Actions Android APK workflow.

## Requirements
- Unity 6.0 (the project currently targets 6000.0.32f1).
- Install Android Build Support, Android SDK & NDK Tools, and OpenJDK using Unity Hub.

## Run locally
1. Clone/download this repository.
2. Open it in Unity Hub with Unity 6.0.
3. Wait for the project to import.
4. Press Play. The world is generated when the empty scene starts.
5. Desktop: WASD/arrow keys to move, Shift to run, hold right mouse button and move to rotate the camera.
6. Android: drag the left side to move and the right side to rotate the camera.

## Build an APK
Use File → Build Settings → Android → Switch Platform, then build. The Editor build method is AndroidBuild.Build; it creates Build/Prototype.apk.

## GitHub Actions
The workflow .github/workflows/android-apk.yml builds an APK on pushes to main or when manually dispatched. It requires a valid Unity license configured as the repository Actions secret UNITY_LICENSE. A successful workflow run is required before an APK artifact exists. Uploading source code alone does not create an APK.

## Next development milestones
1. Add vehicle driving and traffic.
2. Add mission markers, objectives and a basic wanted/alert system.
3. Add character animations, sound and better art assets.
4. Optimize the city and touch interface for mid-range Android phones.
