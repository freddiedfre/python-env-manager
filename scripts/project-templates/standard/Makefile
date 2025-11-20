.PHONY: install test lint clean

install:
	pip install -e .
	pip install -r requirements-dev.txt

test:
	pytest

lint:
	ruff check .
	mypy src

clean:
	rm -rf build dist .pytest_cache .ruff_cache .mypy_cache
	find . -name "*.pyc" -delete
	find . -name "__pycache__" -delete
