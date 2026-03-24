# Desktop Label Helper

Small macOS menu bar utility that shows a floating badge for the current Desktop on your primary display.

The badge follows Space changes and shows labels like:

- `1 General`
- `2 Writing`
- `3 Music`
- `4 Business`

You can edit the labels from the app's Settings window.

## Features

- Menu bar app with a tiny floating badge
- Badge appears across Spaces
- Updates when the active Desktop changes
- Editable desktop labels
- Drag-to-position badge with saved placement

## Build

Open `DesktopLabelHelper.xcodeproj` in Xcode and run the `DesktopLabelHelper` scheme.

Or build from Terminal:

```bash
xcodebuild \
  -project DesktopLabelHelper.xcodeproj \
  -scheme DesktopLabelHelper \
  -configuration Release \
  -destination 'platform=macOS,arch=arm64' \
  build
```

For an unsigned build:

```bash
xcodebuild \
  -project DesktopLabelHelper.xcodeproj \
  -scheme DesktopLabelHelper \
  -configuration Release \
  -destination 'platform=macOS,arch=arm64' \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build
```

## Download

Download the latest app from the GitHub Releases page for this repository.

If macOS warns because the app is not notarized, use right-click `Open` the first time.
