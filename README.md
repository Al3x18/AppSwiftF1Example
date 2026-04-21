# AppSwiftF1Example

`AppSwiftF1Example` is a lightweight iOS SwiftUI sample app that shows how to use [SwiftF1Telemetry](https://github.com/Al3x18/SwiftF1Telemetry) in a real project.

Repository available on Swift Package Index: [SwiftF1Telemetry](https://swiftpackageindex.com/Al3x18/SwiftF1Telemetry)

## Features

- Season / event / session / driver selection
- Single-driver fastest lap analysis
- Two-driver fastest lap comparison
- Charts for speed, throttle, brake, and gear data
- Clear UI state handling (loading, empty, and error)

## Requirements

- macOS with a recent Xcode version
- iOS Simulator or physical iOS device
- Internet connection (to fetch F1 telemetry/session data)

## Quick Start

1. Open `AppSwiftF1Example.xcodeproj` in Xcode.
2. Select the `AppSwiftF1Example` scheme.
3. Run the app on simulator or device.

`SwiftF1Telemetry` is already configured via Swift Package Manager in the project.

## Project Structure

- `AppSwiftF1Example/App/` app entry point and root view
- `AppSwiftF1Example/Views/` main screens
- `AppSwiftF1Example/ViewModels/` UI logic and data loading
- `AppSwiftF1Example/Components/` reusable UI pieces
- `AppSwiftF1Example/Models/` presentation models
- `AppSwiftF1Example/Utilities/` formatters and chart helpers

## Media Gallery

<div align="center">
  <a href="Assets/single-view.png">
    <img src="Assets/single-view.png" alt="Single Driver Screen" width="250" />
  </a>
  <a href="docs/media/compare-view.png">
    <img src="Assets/compare-view.png" alt="Compare Drivers Screen" width="250" />
  </a>
</div>

## Animated Demos

<div align="center">
  <a href="Assets/single-demo.gif">
    <img src="Assets/single-demo.gif" alt="Single Driver Animated Demo" width="250" />
  </a>
  <a href="Assets/compare-demo.gif">
    <img src="Assets/compare-demo.gif" alt="Compare Drivers Animated Demo" width="250" />
  </a>
</div>

## Repository Purpose

This repository is an example app, not a framework. It is intended as a practical reference for integrating and using [SwiftF1Telemetry](https://github.com/Al3x18/SwiftF1Telemetry) in a clean SwiftUI iOS app.
