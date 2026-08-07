"""Fixture that is clean by default but exceeds a low complexity threshold."""


def classify(value):
    """Return a label describing the magnitude of the supplied value."""
    if value < 0:
        return "negative"
    if value == 0:
        return "zero"
    if value < 10:
        return "small"
    if value < 100:
        return "medium"
    return "large"
