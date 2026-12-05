"""A small, ordinary module. It should produce no GitShield findings."""


def greet(name: str) -> str:
    """Return a friendly greeting."""
    return f"Hello, {name}!"


def average(values: list[float]) -> float:
    """Return the arithmetic mean, or 0.0 for an empty list."""
    if not values:
        return 0.0
    return sum(values) / len(values)


if __name__ == "__main__":
    print(greet("lab"))
