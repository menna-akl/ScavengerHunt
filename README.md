# Photo Scavenger Hunt

An interactive iOS application that transforms everyday exploration into a photo-based scavenger hunt.

Developed by **Menna Akl**

## Overview

Photo Scavenger Hunt allows users to complete location-based challenges by submitting photos of their favorite places. The application integrates photo library access, geographic metadata extraction, interactive maps, and dynamic task completion tracking.

## Features

- Interactive scavenger hunt task list
- Individual task detail screens
- Native iOS photo library integration
- Geographic location extraction from photo metadata
- Interactive maps with custom photo annotations
- Real-time task completion indicators
- Photo library permission handling

## Technologies

- Swift
- SwiftUI
- MapKit
- PhotosUI
- CoreLocation
- Xcode
- Git & GitHub

## Architecture

The application uses a modular structure with centralized state management through ObservableObject and SwiftUI's EnvironmentObject.

| File | Purpose |
|---|---|
| ScavengerHuntApp.swift | Application entry point |
| HuntTask.swift | Data model and state management |
| TaskListView.swift | Task list and navigation |
| TaskDetailView.swift | Photo submission and map integration |
| PhotoPicker.swift | Native photo library integration |

## Getting Started

1. Clone this repository.
2. Open `mennaios102p1.xcodeproj` in Xcode.
3. Select an iPhone simulator running iOS 17 or later.
4. Build and run the application.

## Development

Developed as part of the CodePath iOS Development program.

## Author

**Menna Akl**
