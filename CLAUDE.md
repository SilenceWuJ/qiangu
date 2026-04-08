# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Qiangu (千古) is an iOS SwiftUI app for AI chat with multiple AI assistants/agents. It features user authentication (Apple Sign-In), voice input via speech recognition, and persistent message storage using SwiftData.

## Build and Run Commands

### Building and Running

Open the project in Xcode:
```bash
open Qiangu.xcodeproj
```

Build from command line:
```bash
xcodebuild -scheme Qiangu -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Run the app using helper scripts:
```bash
./start_app.sh      # Compiles (if needed), installs and launches the app
./run_app.sh        # Finds existing build, installs and launches
./debug_login.sh    # Rebuilds, installs and launches with log capture for login debugging
```

### Cleaning Build Cache
```bash
xcodebuild clean -scheme Qiangu
```

## Architecture

### Directory Structure

- `Qiangu/` - Main app source code
  - `Models/` - SwiftData models (`Agent.swift`, `Message.swift`)
  - `Services/` - API, authentication, and speech recognition
  - `ViewModels/` - `ChatViewModel` using `@Observable`
  - `Views/` - SwiftUI views (`LoginView`, `AgentsListView`, `ChatView`, `MessageBubbleView`)
  - `QianguApp.swift` - App entry point with SwiftData model container setup

### Key Components

**Navigation Flow:**
`LoginView` → `AgentsListView` → `ChatView`

State is managed in `QianguApp.swift`'s `ContentView`:
- `showLogin`: Controls whether login screen is shown
- `selectedAgent`: Holds the currently selected AI agent for chat

**Services:**
- `AuthService` - Handles Apple Sign-In (and test login for simulator). Stores auth tokens in Keychain via `KeychainHelper`. Simulator uses `simulateAppleSignIn()` for development.
- `APIService` - REST API client for fetching agents and sending chat messages
- `SpeechRecognizer` - Wraps `SFSpeechRecognizer` for voice-to-text input (Chinese locale `zh-CN`)

**Data Layer:**
- `Message` - SwiftData `@Model` with `id`, `content`, `isUser`, `timestamp`, `agentId`
- `Agent` - Codable struct with agent metadata (id, name, avatar, description, greeting, systemPrompt, apiEndpoint)

**View Model:**
- `ChatViewModel` - `@Observable` class managing message state, typing indicators, recording state, and speech recognition

### Color Scheme

The app uses a golden/yellow theme:
- Primary background: `#FFF8DC` (Cornsilk)
- Golden accent: `#FFD700` (Gold)
- User bubble: `#FFC107` (Amber) or `#FF8F00` (Dark Orange in dark mode)

## Development Notes

### Simulator Development

For Apple Sign-In testing on simulator, use the "测试登录（开发模式）" button (only visible in DEBUG builds). The `AuthService.simulateAppleSignIn()` creates a mock user ID.

### Required Permissions

The app requires the following Info.plist entries (added automatically by Xcode or via `add_info_plist_settings.sh`):
- `NSMicrophoneUsageDescription` - For voice input
- `NSSpeechRecognitionUsageDescription` - For speech recognition

### SwiftData

Messages are persisted to local storage via SwiftData. The `ModelContainer` is configured in `QianguApp.swift` and injected into views via `@Environment(\.modelContext)`.

### SwiftUI Patterns

- Uses `@Observable` for view models (iOS 17+)
- Custom `Color(hex:)` extension for hex color values
- `NavigationView` with `toolbar` modifiers for navigation bar customization
