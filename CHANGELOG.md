# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.2] - 2026-08-08

### Fixed

* Fixed the flake8 version reporting script to invoke `flake8 --version` directly as documented since version 1.0.0.
* Removed the remaining dependency on `grep`, GNU grep colour options and `GREP_COLORS` from `src/scripts/show-version.sh`.
* Fixed an implementation mismatch between the version 1.0.0 release notes and the actual version reporting script.

## [1.0.1] - 2026-08-08

### Fixed

* Fixed the flake8 and plugin installation script to use `python -m pip` as documented since version 0.0.2.
* Fixed an implementation mismatch where `src/scripts/install.sh` continued to invoke the standalone `pip` executable.
* Ensured that flake8 and its plugins are installed into the Python environment associated with the executor's `python` command.

## [1.0.0] - 2026-08-08

First stable release of the flake8 CircleCI Orb.

### Changed

* Simplified the flake8 version reporting script to invoke `flake8 --version` directly.
* Removed the dependency on `grep`, GNU grep colour options and `GREP_COLORS` from the version reporting step.
* Improved compatibility with custom Docker executors by reducing unnecessary runtime dependencies.
* Updated the README examples to use `orbss/flake8@1.0.0`.
* Declared the Orb's public API stable and established Semantic Versioning for subsequent releases.

## [0.0.2] - 2026-08-08

### Changed

* Changed the flake8 and plugin installation command from `pip` to `python -m pip`.
* Ensured that flake8 and its plugins are installed into the Python environment associated with the executor's `python` command instead of relying on the standalone `pip` executable found in `PATH`.
* Updated the README examples to use `orbss/flake8@0.0.2`.

## [0.0.1] - 2026-08-07

Initial release of the flake8 CircleCI Orb.

### Added

* Added the `flake8/install` command for installing flake8 with `pip`.
* Added the `flake8/execute` command for running flake8 against Python source files.
* Added the configurable `flake8/default` Python executor.
* Added support for installing flake8 plugins with the `plugins` parameter.
* Added `require-plugins` support so a missing plugin fails the step instead of silently reducing the checks.
* Added support for explicit flake8 configuration files with `config-file` and `append-config-file`.
* Added `isolated` support for runs that must ignore every configuration file.
* Added code selection and ignore controls with `selected-codes`, `extend-selected-codes`, `ignored-codes`, `extend-ignored-codes` and `per-file-ignores`.
* Added exclusion controls with `excluded-paths` and `extend-excluded-paths`.
* Added `filename-patterns` for widening the recursive search beyond `*.py`.
* Added configurable thresholds with `max-line-length`, `max-doc-length` and `max-complexity`.
* Added reporting controls with `show-source`, `statistics`, `count`, `format` and `verbose`.
* Added `disable-noqa` for auditing suppressed violations.
* Added `doctests` support for checking doctest syntax.
* Added a configurable subprocess count with `jobs`.
* Added configurable colour output for CircleCI logs and artifacts.
* Added `output-file` and `tee` support for saving flake8 output as a CircleCI artifact.
* Added `exit-zero` support for report-generation steps that should not fail when violations are found.
* Added `extra-args` for flake8 command-line options that are not exposed directly by the Orb.
* Added examples for checking, installation, plugins and artifact reporting.
* Added integration tests covering commands, parameters, installation and executor resource classes.
* Added Orb linting, packing, review and ShellCheck to the development pipeline.
* Added production publishing from Semantic Versioning tags.

### Changed

* `targets`, `plugins` and `extra-args` are parsed as whitespace-separated Bash arrays without pathname expansion.
* Documented the limitations of whitespace-separated `targets` and `extra-args`.
* Documented flake8 exit codes used by the Orb, including command-line and configuration errors.
* Documented that `exit-zero` masks `E902` and `E999`, because flake8 reports both as violations.

### Fixed

* Prevented `isolated` from being combined with `config-file`, which flake8 accepts while silently discarding the configuration file.
* Prevented a repeated `output-file` step from appending to an earlier report, because flake8 opens the file in append mode.
* Prevented unintended Bash pathname expansion when parsing `targets` and `extra-args`.

[Unreleased]: https://github.com/circleci-orbs-mamono210/flake8/compare/v1.0.2...HEAD
[1.0.2]: https://github.com/circleci-orbs-mamono210/flake8/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/circleci-orbs-mamono210/flake8/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/circleci-orbs-mamono210/flake8/compare/v0.0.2...v1.0.0
[0.0.2]: https://github.com/circleci-orbs-mamono210/flake8/compare/v0.0.1...v0.0.2
[0.0.1]: https://github.com/circleci-orbs-mamono210/flake8/releases/tag/v0.0.1
