.PHONY: install test lint run clean

install:
	pip install -r requirements.txt

test:
	pytest

lint:
	ruff check .
	mypy .

run:
	uvicorn app.main:app --reload

clean:
	rm -rf __pycache__ .pytest_cache
