.PHONY: install test lint clean deploy

install:
	pip install -r requirements.txt

test:
	pytest

lint:
	ansible-lint .
	ruff check .

deploy:
	ansible-playbook site.yml

clean:
	rm -rf __pycache__ .pytest_cache
