.PHONY: help test coverage coverage-html lint format diagrams

help:
	@echo "Available targets:"
	@echo "  test            Run unit tests with coverage summary"
	@echo "  coverage        Alias for test"
	@echo "  coverage-html   Generate HTML coverage report under htmlcov/"
	@echo "  lint            Run black --check, mypy, flake8, and pylint"
	@echo "  format          Format sources with black"
	@echo "  diagrams        Render PlantUML sources under docs/architecture/diagrams/"

test coverage:
	coverage run -m unittest discover
	coverage report

coverage-html:
	coverage html

lint:
	black --check .
	mypy .
	flake8 .
	pylint cubigma tests

format:
	black .

diagrams:
	plantuml -tsvg -o . docs/architecture/diagrams/*.puml
