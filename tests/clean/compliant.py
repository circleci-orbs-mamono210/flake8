"""Fixture that flake8 accepts with the default parameters."""


def build_greeting(name, punctuation="!"):
    """Return a greeting built from the supplied name and punctuation."""
    return "Hello, {name}{punctuation}".format(
        name=name, punctuation=punctuation
    )


GREETINGS = [build_greeting("world"), build_greeting("flake8", "?")]
