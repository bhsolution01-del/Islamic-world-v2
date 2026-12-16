# iOS setup

The Dart source, `Info.plist`, `AppDelegate.swift`, Swift bridging header and
Flutter xcconfig files in this folder are part of the Islamic World foundation.

What is **not** present yet is the Xcode project itself:

- `Runner.xcodeproj/project.pbxproj`
- `Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme`
- `Runner.xcworkspace/`
- `Base.lproj/LaunchScreen.storyboard`, `Base.lproj/Main.storyboard`
- `Assets.xcassets/LaunchImage.imageset` and app icon PNGs

These were intentionally not hand-authored, because a hand-written `.pbxproj`
cannot be validated without an installed Flutter/Xcode toolchain, and a broken
project file is worse than an absent one.

## Generating the Xcode project

With the Flutter SDK installed, run this from the project root:

```bash
flutter create --org com.islamicworld --project-name islamic_world --platforms=ios .
```

`flutter create` adds any missing platform files and will not touch `lib/`,
`test/` or the read-only `quran/` dataset.
