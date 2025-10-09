# Contributing to please

Thank you for your interest in contributing to `please`! This document provides guidelines for contributing to the project.

## Code of Conduct

This project follows the [Contributor Covenant](https://www.contributor-covenant.org/) Code of Conduct. By participating, you agree to uphold this code.

## Getting Started

### Prerequisites

- Bash 4+
- Git
- Make (optional, for build automation)
- ShellCheck (optional, for linting)

### Development Setup

1. **Fork the repository**
   ```bash
   # Fork on GitHub, then clone your fork
   git clone https://github.com/YOUR_USERNAME/please.git
   cd please
   ```

2. **Set up the development environment**
   ```bash
   # Make scripts executable
   chmod +x *.sh tests/*.sh
   
   # Run tests to ensure everything works
   make test
   ```

3. **Create a development branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

## Development Workflow

### 1. Making Changes

- Keep changes small and focused
- Follow the existing code style
- Add tests for new functionality
- Update documentation as needed

### 2. Code Style

- Use 2 spaces for indentation
- Use descriptive variable names
- Add comments for complex logic
- Follow shell scripting best practices

### 3. Testing

Run the test suite before submitting:

```bash
# Run all tests
make test

# Run specific test suites
make test-core
make test-install

# Run with verbose output
./tests/run_tests.sh -v
```

### 4. Linting

Check your code with ShellCheck:

```bash
# Install ShellCheck (if not already installed)
# Ubuntu/Debian: sudo apt-get install shellcheck
# macOS: brew install shellcheck
# Arch: sudo pacman -S shellcheck

# Lint the code
make lint
```

## Submitting Changes

### 1. Commit Messages

Use clear, descriptive commit messages:

```
feat: add support for custom cooldown time
fix: handle edge case in permission detection
docs: update installation instructions
test: add tests for new functionality
```

### 2. Pull Request Process

1. **Create a pull request**
   - Use a descriptive title
   - Reference any related issues
   - Include a summary of changes

2. **Fill out the PR template**
   - Describe what you changed
   - Explain why you made the changes
   - List any breaking changes
   - Include screenshots if applicable

3. **Wait for review**
   - Address any feedback
   - Make requested changes
   - Respond to comments

### 3. PR Template

```markdown
## Description
Brief description of the changes.

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update
- [ ] Test improvement

## Testing
- [ ] Tests pass locally
- [ ] New tests added for new functionality
- [ ] Manual testing completed

## Checklist
- [ ] Code follows the project's style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No breaking changes (or clearly documented)
```

## Areas for Contribution

### 1. Bug Fixes

- Fix permission detection edge cases
- Improve error handling
- Fix shell compatibility issues

### 2. New Features

- Additional shell support (Fish, Dash)
- Configuration options
- Integration with package managers
- Performance improvements

### 3. Documentation

- Improve installation instructions
- Add more examples
- Create video tutorials
- Translate documentation

### 4. Testing

- Add more test cases
- Improve test coverage
- Add performance tests
- Add integration tests

### 5. Infrastructure

- CI/CD improvements
- Automated releases
- Package repository setup
- Docker support

## Development Guidelines

### Shell Compatibility

When adding new features, ensure compatibility with:

- Bash 4+
- Zsh (with `emulate bash`)
- Fish (via wrapper)
- Dash (limited support)

### Testing Strategy

1. **Unit Tests**: Test individual functions
2. **Integration Tests**: Test the full workflow
3. **Compatibility Tests**: Test on different shells
4. **Performance Tests**: Ensure no performance regression

### Code Organization

- Keep the main script (`please.sh`) focused and minimal
- Move complex logic to helper functions
- Use descriptive function names
- Add comments for complex logic

### Error Handling

- Provide clear error messages
- Handle edge cases gracefully
- Don't fail silently
- Log errors when appropriate

## Release Process

### Version Numbering

We follow [Semantic Versioning](https://semver.org/):

- **MAJOR**: Breaking changes
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

### Release Checklist

- [ ] All tests pass
- [ ] Documentation updated
- [ ] Version number updated
- [ ] Changelog updated
- [ ] Release notes prepared

## Getting Help

### Questions

- Check the [GitHub issues](https://github.com/makalin/please/issues)
- Search existing discussions
- Create a new issue with the "question" label

### Discussions

- Use GitHub Discussions for general questions
- Share ideas and feedback
- Ask for help with implementation

### Code Review

- Be constructive and helpful
- Focus on the code, not the person
- Ask questions to understand the reasoning
- Suggest improvements

## Recognition

Contributors will be recognized in:

- README.md contributors section
- Release notes
- GitHub contributors page

## License

By contributing to this project, you agree that your contributions will be licensed under the same MIT License as the project.

## Thank You

Thank you for contributing to `please`! Your contributions help make the project better for everyone.
