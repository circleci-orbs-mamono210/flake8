# Test fixtures

Fixtures used by `.circleci/test-deploy.yml`. flake8 exits 0 when it finds no
Python files, so the tests need real sources to be meaningful.

- `clean/compliant.py` reports no violations under flake8's defaults, so the
  default parameters must exit 0 on it. It stops being clean at
  `max-line-length: 40`, where it reports exactly six `E501` lines. The
  `max-line-length` test and the report-truncation test both depend on that
  count, so keep it in mind when editing the fixture.
- `clean/complexity.py` also reports no violations under the defaults, because
  the McCabe check is off unless a threshold is set. It reports `C901` at
  `max-complexity: 3`, which is what proves the parameter reached flake8.
- `violations/spacing.py` reports `E231` and nothing else. It backs the
  `extend-ignored-codes` test, and it must stay silent under `selected-codes: F`.
  Note that its `left+right` expression also matches `E226`, which is in
  flake8's default ignore list and therefore only surfaces under
  `selected-codes` or `ignored-codes`.
- `violations/unused_import.py` reports `F401` and nothing else. It backs the
  `output-file`, `tee` and `exit-zero` tests, and it must stay reported under
  `selected-codes: F`.

Do not introduce any other violation into these files. Several tests assert on
the absence of a code as well as its presence, so an extra violation would make
them pass or fail for the wrong reason.
