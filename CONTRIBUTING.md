# Contributing to EchoFocus

Thank you for your interest in contributing to EchoFocus! This document provides guidelines and instructions for contributing to the project.

## Getting Started

### Prerequisites

- Xcode 14.0+
- iOS 16.0+
- Swift 5.7+
- Git

### Setting Up the Development Environment

1. Clone the repository
```bash
git clone https://github.com/yourusername/echofocus.git
```

2. Open the project in Xcode
```bash
cd echofocus
open EchoFocus/EchoFocus.xcodeproj
```

3. Build and run the project on your device or simulator

## Development Workflow

### Branching Strategy

We use a simplified Git flow with the following branches:

- `main`: The main branch containing stable code
- `develop`: Development branch for integrating features
- `feature/feature-name`: Feature branches for new features
- `bugfix/bug-description`: Bugfix branches for fixing issues

### Creating a New Feature

1. Create a new branch from `develop`
```bash
git checkout develop
git pull
git checkout -b feature/your-feature-name
```

2. Implement your feature

3. Write tests for your feature

4. Submit a pull request to the `develop` branch

### Fixing a Bug

1. Create a new branch from `develop`
```bash
git checkout develop
git pull
git checkout -b bugfix/bug-description
```

2. Fix the bug

3. Write tests to verify the fix

4. Submit a pull request to the `develop` branch

## Code Style Guidelines

### Swift Style Guide

We follow the [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/) and the [Ray Wenderlich Swift Style Guide](https://github.com/raywenderlich/swift-style-guide).

Key points:
- Use 4 spaces for indentation
- Use camelCase for variable and function names
- Use PascalCase for type names
- Use descriptive names that clarify intent
- Add documentation comments for public APIs

### SwiftUI Best Practices

- Keep view components small and focused
- Extract reusable components into separate views
- Use environment objects for dependency injection
- Follow the MVVM pattern where appropriate

### Audio Processing Guidelines

- Optimize for performance in audio processing code
- Use the Accelerate framework for computationally intensive operations
- Handle audio interruptions gracefully
- Test on real devices for accurate audio performance

## Testing

### Unit Tests

- Write unit tests for all business logic
- Aim for high test coverage of model and service classes
- Use XCTest for unit testing

### UI Tests

- Write UI tests for critical user flows
- Use XCUITest for UI testing
- Test on multiple device sizes when possible

### Performance Tests

- Write performance tests for audio processing components
- Benchmark critical operations
- Test with various audio inputs

## Documentation

### Code Documentation

- Use documentation comments (`///`) for public APIs
- Document parameters, return values, and throws clauses
- Include examples for complex functions

### Architecture Documentation

- Update architecture diagrams when making significant changes
- Document new components in the appropriate markdown files
- Keep the README up to date

## Pull Request Process

1. Ensure your code follows the style guidelines
2. Update documentation as necessary
3. Add or update tests as appropriate
4. Make sure all tests pass
5. Submit your pull request with a clear description of the changes
6. Address any feedback from code reviews

## Feature Requests and Bug Reports

- Use GitHub Issues to report bugs or request features
- Provide detailed steps to reproduce bugs
- For feature requests, explain the use case and benefits

## Audio Processing Contributions

When contributing to the audio processing components:

1. Understand the existing audio pipeline (see Documentation/AudioPipeline.md)
2. Test changes with various audio environments
3. Measure and document performance impacts
4. Consider battery usage implications
5. Provide sample audio files for testing if relevant

## UI/UX Contributions

When contributing to the user interface:

1. Follow Apple's Human Interface Guidelines
2. Ensure accessibility compliance
3. Test on multiple device sizes
4. Consider both light and dark mode
5. Provide screenshots or videos demonstrating changes

## License

By contributing to EchoFocus, you agree that your contributions will be licensed under the project's MIT License.

