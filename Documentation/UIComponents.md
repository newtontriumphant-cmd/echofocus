# EchoFocus UI Components

This document provides an overview of the key UI components in the EchoFocus app.

## Overview

EchoFocus uses SwiftUI to create a modern, responsive user interface that follows Apple's Human Interface Guidelines. The UI is designed to be clean, intuitive, and focused on the core functionality of the app.

## Main Screens

### 1. Dashboard

The Dashboard is the main entry point of the app, providing quick access to key features:

- **Welcome Section**: Personalized greeting and app introduction
- **Environment Analysis Card**: Real-time visualization of the ambient noise environment
- **Quick Start Section**: Buttons to start a focus session or use recommended soundscapes
- **Recent Sessions Section**: List of recently completed focus sessions
- **Favorite Soundscapes Section**: Horizontal scrolling list of favorite soundscapes

Key components:
- `EnvironmentAnalysisCard`: Visualizes the current audio environment
- `RecentSessionCard`: Displays information about a completed session
- `FavoriteSoundscapeCard`: Shows a favorite soundscape with quick-start capability

### 2. Focus Session

The Focus Session screen is active during a focus session, providing:

- **Session Info**: Details about the current session and soundscape
- **Audio Visualization**: Dual-wave display showing environmental noise and counter-sounds
- **Timer Display**: Circular progress indicator with remaining time
- **Controls**: Pause/resume and end session buttons
- **Environment Info**: Optional display of current environment analysis

Key components:
- `AudioVisualization`: Animated waveform visualization of audio
- `SessionTimer`: Circular progress timer with time display
- `EnvironmentInfoPanel`: Compact display of environment analysis

### 3. Soundscape Library

The Soundscape Library allows browsing and managing soundscapes:

- **Categories**: Tabs or filters for different soundscape types
- **Soundscape Grid**: Visual grid of available soundscapes
- **Soundscape Details**: Expanded view with description and controls
- **Favorites Management**: Add/remove soundscapes from favorites

Key components:
- `SoundscapeCard`: Displays a soundscape with visual indicators
- `SoundscapeDetailView`: Expanded view with full information
- `CategorySelector`: Filtering interface for soundscape types

### 4. Statistics

The Statistics screen provides insights into focus habits:

- **Summary Cards**: Key metrics like total focus time and average session length
- **Charts**: Visual representations of focus patterns
- **Session History**: Detailed list of past sessions
- **Achievements**: Progress towards focus goals

Key components:
- `StatSummaryCard`: Displays a key metric with icon and description
- `FocusChart`: Various chart types (bar, line, pie) for data visualization
- `SessionHistoryList`: Scrollable, filterable list of past sessions
- `AchievementCard`: Visual representation of achievement progress

### 5. Settings

The Settings screen allows customization of the app:

- **Theme Settings**: App appearance customization
- **Audio Settings**: Quality and processing options
- **Notification Settings**: Focus session reminders and alerts
- **Data Management**: Options for history and preferences

Key components:
- `SettingsSection`: Grouped settings with header
- `SettingsToggle`: Toggle switch with label and description
- `SettingsPicker`: Selection control for options

## Reusable Components

### Cards

Cards are used throughout the app to display discrete pieces of information:

- `StandardCard`: Base card with consistent styling
- `ActionCard`: Card with tap/swipe actions
- `ExpandableCard`: Card that can expand to show more details

### Buttons

Custom button styles maintain consistency:

- `PrimaryButton`: Main action buttons
- `SecondaryButton`: Less prominent actions
- `IconButton`: Icon-only buttons with tooltips

### Visualizations

Visual elements that represent data:

- `WaveformView`: Audio waveform visualization
- `ProgressRing`: Circular progress indicator
- `FrequencySpectrum`: Visualization of audio frequency content

### Navigation

Navigation components for moving between screens:

- `TabBar`: Main navigation tabs
- `NavigationHeader`: Screen headers with back button and actions
- `ModalPresentation`: Sheet and popover presentations

## Theming System

EchoFocus includes a flexible theming system:

- **Color Schemes**: Light, dark, and system modes
- **Accent Colors**: User-selectable accent color
- **Typography**: Consistent text styles across the app
- **Spacing**: Standardized spacing system for layout

## Accessibility

Accessibility features are built into all components:

- **VoiceOver Support**: All elements have appropriate accessibility labels
- **Dynamic Type**: Text scales with system settings
- **Reduced Motion**: Alternative animations for users with motion sensitivity
- **High Contrast**: Sufficient color contrast for readability

## Animation System

Animations enhance the user experience:

- **Transitions**: Smooth transitions between screens and states
- **Feedback Animations**: Visual feedback for user actions
- **Audio Visualizations**: Real-time animations synchronized with audio
- **Progress Indicators**: Animated indicators for ongoing processes

## Layout Adaptability

The UI adapts to different devices and orientations:

- **Device Classes**: Optimized layouts for iPhone and iPad
- **Orientation Support**: Responsive design for portrait and landscape
- **Size Classes**: Layout adjustments based on available space
- **Safe Areas**: Proper handling of device-specific safe areas

## Design Language

The overall design language emphasizes:

- **Clarity**: Clear information hierarchy and readability
- **Deference**: Content-focused design that lets the functionality shine
- **Depth**: Subtle use of shadows and layering to create visual hierarchy

## Implementation Notes

- All UI components are implemented in SwiftUI
- Combine is used for reactive updates to UI based on state changes
- Custom drawing is used for specialized visualizations
- Core Animation is leveraged for complex animations

