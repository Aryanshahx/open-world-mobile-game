# Open World Mobile — Godot 4

An original third-person 3D open-world mobile prototype. This is an original project inspired by the open-world genre, not a copy of GTA characters, maps, branding or assets.

## Current prototype
- Procedurally generated city blocks, roads, pavements, buildings and a small park.
- Third-person capsule character with collision and gravity.
- Keyboard movement and run support.
- Touch controls: drag the left half of the screen to move; drag the right half to rotate the camera.
- Android export preset and GitHub Actions APK workflow.

## Android APK
1. Open the repository's **Actions** tab.
2. Select **Build Godot Android APK**.
3. Tap **Run workflow**, or wait for it to run after a project-code push.
4. Open the successful run and download the **OpenWorldMobile-Android-APK** artifact.

## Local development
Open this folder in Godot 4.3 or later. For Android export, install matching Godot export templates and configure Android SDK/JDK in Editor Settings.

## Controls
- Desktop: WASD or arrow keys to move; Shift to run; hold right mouse button and move to rotate camera.
- Android: drag left half to move; drag right half to look around.

The first build uses placeholder 3D geometry. Next milestones: virtual joystick/run button, vehicle driving, traffic, missions, NPCs, character models, sound and mobile performance optimization.
