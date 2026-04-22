# caizi-test-management-lab

This repository is a complete test-management lab setup for a Java project.

## Modules

- Git repository: GitHub repository managed with `git` and `gh`
- Continuous integration: GitHub Actions workflow in `.github/workflows/ci.yml`
- Issue tracking: GitHub Issues with bug report template

## Project goals

- `build`: export a complete JAR package with `mvn clean package`
- `test`: execute automated unit tests with `mvn test`

## Smoke test

The CI workflow runs on push and pull request. It installs JDK 17 and executes:

```bash
mvn -B test
```

Jenkins is acceptable in class, but this repository uses GitHub Actions as the continuous integration and test platform.

## Suggested bug registration

Create an issue for the `NameFormatter` module:

- Title: `normalizeDisplayName should handle null input gracefully`
- Severity: Medium
- Priority: High
- Expected: return a user-friendly value or validation message
- Actual: currently throws `NullPointerException`

