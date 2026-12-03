.PHONY: help install test coverage coverage-html lint format diagrams

help:
	@echo "Available targets:"
	@echo "  install         Sync deps with uv (uv sync --group dev)"
	@echo "  test            Run unit tests with coverage summary"
	@echo "  coverage        Alias for test"
	@echo "  coverage-html   Generate HTML coverage report under htmlcov/"
	@echo "  lint            Run ruff check and mypy"
	@echo "  format          Format sources with ruff"
	@echo "  diagrams        Render PlantUML sources under docs/architecture/diagrams/"

install:
	uv sync --group dev

test coverage:
	uv run coverage run -m unittest discover
	uv run coverage report

coverage-html:
	uv run coverage html

lint:
	uv run ruff check .
	uv run mypy .

format:
	uv run ruff format .

diagrams:
	plantuml -tsvg -o . docs/architecture/diagrams/*.puml
