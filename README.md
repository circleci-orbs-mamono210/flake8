# Flake8 Orb

[![CircleCI Build Status](https://circleci.com/gh/circleci-orbs-mamono210/flake8.svg?style=shield)](https://circleci.com/gh/circleci-orbs-mamono210/flake8) [![CircleCI Orb Version](https://badges.circleci.com/orbs/orbss/flake8.svg)](https://circleci.com/orbs/registry/orb/orbss/flake8) [![GitHub License](https://img.shields.io/badge/license-MIT-lightgrey.svg)](https://github.com/circleci-orbs-mamono210/flake8/blob/main/LICENSE)

A CircleCI Orb for running [flake8](https://flake8.pycqa.org/), the Python style guide enforcement tool.

This Orb provides:

* A command for installing flake8 and its plugins with `python -m pip`
* A command for executing flake8
* A configurable Python executor
* Code selection and ignore lists, including per-file ignores
* Line length, doc length and McCabe complexity thresholds
* Include, exclude and extend-exclude patterns
* Report capture to a file for storage as a build artifact
* Support for `setup.cfg`, `tox.ini`, `.flake8` and other flake8 configuration files

## Orb Registry

The published Orb, parameter reference and generated examples are available in the CircleCI Orb Registry:

https://circleci.com/developer/orbs/orb/orbss/flake8

## Quick Start

The default executor uses a CircleCI Python convenience image. flake8 is not preinstalled, so run `flake8/install` before `flake8/execute`.

```yaml
version: 2.1

orbs:
  flake8: orbss/flake8@1.0.1

jobs:
  execute-flake8:
    executor: flake8/default
    steps:
      - checkout
      - flake8/install
      - flake8/execute

workflows:
  flake8:
    jobs:
      - execute-flake8
```

By default, flake8 checks the current working directory recursively and the job fails when any violation is reported. Adding `show-source: true` prints the offending line under each violation, which usually makes a failure actionable without opening the file.

Before running the checks, `flake8/execute` prints the installed flake8 version using `flake8 --version`.

## Using an Existing Executor

The commands can be used with an existing Docker executor. Run `flake8/install` when the selected image does not already provide flake8.

`flake8/install` invokes pip through `python -m pip`, so packages are installed into the Python environment associated with the `python` command in the executor.

```yaml
version: 2.1

orbs:
  flake8: orbss/flake8@1.0.1

jobs:
  execute-flake8:
    docker:
      - image: cimg/python:3.13
    steps:
      - checkout
      - flake8/install:
          version: "7.3.0"
      - flake8/execute:
          targets: src

workflows:
  flake8:
    jobs:
      - execute-flake8
```

Pinning the flake8 version is strongly recommended. A new flake8 release can add checks or change existing ones, and an unpinned install can turn a green pipeline red without any change to the repository.

## Configuration Files

flake8 reads the `[flake8]` section of `setup.cfg`, `tox.ini` or `.flake8` automatically.

```ini
[flake8]
max-line-length = 100
extend-ignore = E203,W503
per-file-ignores =
    __init__.py:F401
```

The Orb only passes a flag when the parameter differs from flake8's own default, so settings in the configuration file are preserved unless the Orb parameter explicitly overrides them.

Use `config-file` to point at a different file. That file then becomes the authoritative source and every other configuration file is ignored:

```yaml
- flake8/execute:
    config-file: build/flake8.cfg
```

Use `append-config-file` instead when the extra file should be read *in addition to* the discovered ones. It is read last, so it takes the highest precedence:

```yaml
- flake8/execute:
    append-config-file: build/ci-overrides.cfg
```

`isolated: true` ignores every configuration file, so only the parameters of the step decide the outcome.

> flake8 itself accepts `--isolated` together with `--config` and then silently drops `--config`, which makes a misconfigured job look like a passing one. This Orb refuses the combination and fails the step instead.

## Checking Selected Paths

Use `targets` to select files or directories.

```yaml
- flake8/execute:
    targets: src tests scripts
```

`targets` is parsed as a whitespace-separated list. Each resulting item is passed to flake8 as a separate argument.

The Orb does not ask Bash to perform pathname expansion while parsing this parameter. Characters such as `*`, `?` and `[]` are therefore preserved and passed literally to flake8 rather than being expanded according to files in the CircleCI checkout.

Because the parameter is whitespace-separated, paths containing whitespace are not currently supported.

flake8 only visits files matching `*.py` during a recursive search. Use `filename-patterns` to widen that:

```yaml
- flake8/execute:
    filename-patterns: "*.py,*.pyi"
```

## Excluding Paths

flake8's exclusion options take **comma-separated glob patterns**, not regular expressions.

`extend-excluded-paths` adds to flake8's built-in exclusions, which already cover `.git`, `__pycache__`, `.tox`, `.nox`, `.eggs` and similar directories.

```yaml
- flake8/execute:
    extend-excluded-paths: migrations,vendor
```

`excluded-paths` replaces the built-in list entirely, so use it only when that is intended.

## Selecting and Ignoring Codes

flake8 ships with a default ignore list of `E121,E123,E126,E226,E24,E704,W503,W504`.

`extend-ignored-codes` adds to that list and is what most projects want:

```yaml
- flake8/execute:
    extend-ignored-codes: E203,W503
```

`ignored-codes` replaces the default list, and `selected-codes` limits the report to the listed prefixes. Both discard the default ignore list, so codes such as `E226` that are normally silent start being reported:

```yaml
- flake8/execute:
    selected-codes: E,F
```

`per-file-ignores` applies different ignore lists to different files. It is passed to flake8 as a single argument, so the whitespace inside it is preserved:

```yaml
- flake8/execute:
    per-file-ignores: "__init__.py:F401 tests/*:S101"
```

## Thresholds

```yaml
- flake8/execute:
    max-complexity: "10"
    max-doc-length: "72"
    max-line-length: "100"
```

`max-complexity` enables the McCabe check, which is disabled by default, and reports `C901` for any function above the threshold. `max-doc-length` enables `W505` for documentation and comment lines, which is also off by default.

## Plugins

flake8 plugins are ordinary pip packages that register additional violation codes. Install them alongside flake8 with the `plugins` parameter, which is whitespace-separated so each entry may carry its own version specifier:

```yaml
- flake8/install:
    plugins: flake8-bugbear flake8-docstrings==1.7.0
    version: "7.3.0"
```

The installation command uses `python -m pip`, ensuring that flake8 and its plugins are installed into the Python environment associated with the executor's `python` command.

A job that silently loses a plugin keeps passing with fewer checks than intended. `require-plugins` turns that into a hard failure:

```yaml
- flake8/execute:
    require-plugins: flake8-bugbear,flake8-docstrings
```

A missing required plugin is a critical failure in flake8, so it fails the step even when `exit-zero: true` is enabled.

Options a plugin exposes but this Orb does not can be passed with `extra-args`:

```yaml
- flake8/execute:
    extra-args: --docstring-convention google
```

Multiple arguments can be supplied as a whitespace-separated string. The Orb splits `extra-args` on whitespace and passes each item to flake8 as a separate argument.

Bash pathname expansion is not performed during this parsing. Values containing `*`, `?` or `[]` are therefore not expanded according to files in the CircleCI checkout.

`extra-args` is not evaluated as a shell command line. Shell quoting syntax inside the parameter is not reinterpreted, so an argument that needs embedded whitespace should use a dedicated Orb parameter where one is available. `per-file-ignores` is the usual case.

## Saving the Report as an Artifact

Use `output-file` to write the report to a file. The parent directory is created automatically.

```yaml
version: 2.1

orbs:
  flake8: orbss/flake8@1.0.1

jobs:
  execute-flake8:
    executor: flake8/default
    steps:
      - checkout
      - flake8/install

      - flake8/execute:
          color: never
          exit-zero: true
          output-file: reports/flake8.txt
          statistics: true

      - store_artifacts:
          path: reports

      - flake8/execute:
          show-source: true

workflows:
  flake8:
    jobs:
      - execute-flake8
```

`exit-zero: true` prevents the reporting step from stopping the job when violations are found, so the artifact is stored. The second run is the one that decides whether the job passes.

`color: never` keeps ANSI escape sequences out of the file. Use `color: always` on the gating run instead, so the report is coloured in the CircleCI log, which renders ANSI but is not a TTY.

Two details are worth knowing about `output-file`:

* flake8 writes to the file **instead of** standard output. The `tee` parameter, which defaults to `true`, restores the report in the job log as well. Set it to `false` when the log should stay quiet.
* flake8 opens the file in append mode, so two steps writing to the same path would stack their reports. The Orb truncates the file first, so each step produces a self-contained artifact.

The `count` total is the one piece of output flake8 always sends to standard output, even when `output-file` is set.

## Exit Codes

flake8 returns the following exit codes when used by this Orb:

| Code | Meaning                                                                                                      |
| ---- | ------------------------------------------------------------------------------------------------------------ |
| 0    | No violations reported                                                                                       |
| 1    | Violations reported, or a critical failure such as a missing configuration file or a missing required plugin |
| 2    | Command-line usage error                                                                                     |

`exit-zero` applies to reported violations only. Configuration errors, missing required plugins and command-line errors continue to fail the step, so `exit-zero` cannot hide a broken setup.

It does, however, mask `E902` (file not found) and `E999` (syntax error), because flake8 reports both of those as violations rather than as critical failures. A reporting step that uses `exit-zero` should therefore always be paired with a gating step that does not.

## Commands

### `flake8/install`

Installs flake8 and optional plugins using `python -m pip`.

Using `python -m pip` ensures that packages are installed into the Python environment associated with the executor's `python` command instead of relying on whichever standalone `pip` executable appears first in `PATH`.

| Parameter | Type   | Default | Description                                                   |
| --------- | ------ | ------- | ------------------------------------------------------------- |
| `plugins` | string | `""`    | Whitespace-separated pip packages to install alongside flake8 |
| `version` | string | `""`    | flake8 version to install; empty installs the latest release  |

### `flake8/execute`

Runs flake8 against the selected source files or directories.

Before the linting command runs, the Orb reports the installed flake8 version with `flake8 --version`.

| Parameter               | Type    | Default | Description                                                                                          |
| ----------------------- | ------- | ------- | ---------------------------------------------------------------------------------------------------- |
| `append-config-file`    | string  | `""`    | Extra configuration file read in addition to the discovered ones                                     |
| `color`                 | enum    | `auto`  | Colour the output: `auto`, `always` or `never`                                                       |
| `config-file`           | string  | `""`    | Authoritative configuration file; every other file is ignored                                        |
| `count`                 | boolean | `false` | Print the total number of violations to standard output                                              |
| `disable-noqa`          | boolean | `false` | Report violations on `# noqa` lines as well                                                          |
| `doctests`              | boolean | `false` | Also check the syntax of doctests                                                                    |
| `excluded-paths`        | string  | `""`    | Comma-separated exclusion globs, replaces the built-in list                                          |
| `exit-zero`             | boolean | `false` | Exit successfully when violations are reported; critical failures still fail                         |
| `extend-excluded-paths` | string  | `""`    | Comma-separated exclusion globs, added to the built-in list                                          |
| `extend-ignored-codes`  | string  | `""`    | Codes added to the default ignore list                                                               |
| `extend-selected-codes` | string  | `""`    | Codes added to the default selection                                                                 |
| `extra-args`            | string  | `""`    | Whitespace-separated additional flake8 arguments; shell quoting and glob expansion are not evaluated |
| `filename-patterns`     | string  | `""`    | Comma-separated filename globs visited during recursive searches                                     |
| `format`                | string  | `""`    | Output formatter or `%`-style format string                                                          |
| `ignored-codes`         | string  | `""`    | Codes to ignore, replaces the default ignore list                                                    |
| `isolated`              | boolean | `false` | Ignore every configuration file                                                                      |
| `jobs`                  | string  | `""`    | Number of subprocesses used to run the checks                                                        |
| `max-complexity`        | string  | `""`    | McCabe complexity threshold; empty leaves `C901` disabled                                            |
| `max-doc-length`        | string  | `""`    | Maximum documentation line length; empty leaves `W505` disabled                                      |
| `max-line-length`       | string  | `""`    | Maximum line length                                                                                  |
| `output-file`           | string  | `""`    | Path to write the report to                                                                          |
| `per-file-ignores`      | string  | `""`    | Whitespace-separated `pattern:codes` pairs                                                           |
| `require-plugins`       | string  | `""`    | Plugins that must be installed; never masked by `exit-zero`                                          |
| `selected-codes`        | string  | `""`    | Limit the report to these code prefixes                                                              |
| `show-source`           | boolean | `false` | Print the offending source line under each violation                                                 |
| `statistics`            | boolean | `false` | Print a count per violation code                                                                     |
| `targets`               | string  | `.`     | Whitespace-separated files or directories; shell glob expansion is not performed                     |
| `tee`                   | boolean | `true`  | With `output-file`, also print the report to the job log                                             |
| `verbose`               | boolean | `false` | Print more information about what flake8 is doing                                                    |

## Executor

### `flake8/default`

A configurable CircleCI Python executor for running flake8.

flake8 is not preinstalled. Run `flake8/install` before `flake8/execute`.

| Parameter        | Type   | Default            | Description                       |
| ---------------- | ------ | ------------------ | --------------------------------- |
| `image`          | string | `cimg/python:3.14` | Docker image used by the executor |
| `resource_class` | enum   | `small`            | CircleCI resource class           |

Supported resource classes are `small`, `medium`, `medium+` and `large`.

```yaml
executor:
  name: flake8/default
  image: cimg/python:3.13
  resource_class: medium
```

flake8 defaults to one subprocess per CPU. On a `small` resource class, set `jobs` explicitly if the run becomes unstable.

## Changelog

Release history and notable changes are recorded in [CHANGELOG.md](https://github.com/circleci-orbs-mamono210/flake8/blob/main/CHANGELOG.md).

## Development

The Orb source is stored under `src/` in unpacked Orb format.

The CircleCI pipeline performs:

* Orb linting
* Orb packing
* Orb review
* ShellCheck
* Integration tests
* Production publishing from semantic version tags

The Orb slug has to exist in the registry before the first publish:

```console
circleci orb create orbss/flake8 --no-prompt
```

Production releases use Semantic Versioning tags:

```console
v1.0.1
```

The `v1.0.1` tag publishes Orb version `1.0.1`.

Starting with version 1.0.0, public Orb APIs follow Semantic Versioning. Backward-compatible fixes are released as patch versions, backward-compatible features as minor versions, and incompatible API changes as major versions.

## License

This project is released under the [MIT License](https://github.com/circleci-orbs-mamono210/flake8/blob/main/LICENSE).

