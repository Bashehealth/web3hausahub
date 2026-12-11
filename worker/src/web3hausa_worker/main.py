"""Worker entry point; provider publishing is intentionally not implemented yet."""


def main() -> None:
    raise SystemExit(
        "Worker backend is not configured. No publishing integrations are enabled."
    )


if __name__ == "__main__":
    main()
