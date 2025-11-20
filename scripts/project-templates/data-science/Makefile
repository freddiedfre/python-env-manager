.PHONY: install test lint clean notebook

install:
	conda env update -f environment.yml --prune

test:
	pytest

lint:
	ruff check .

notebook:
	jupyter lab

clean:
	rm -rf __pycache__ .pytest_cache .ipynb_checkpoints
