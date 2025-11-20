.PHONY: install uninstall test lint clean help completion

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

install: ## Install the project locally
	./setup.sh

uninstall: ## Remove the project from the system
	@echo "Removing pem..."
	rm -f $(HOME)/.local/bin/pem
	@echo "To remove configuration and data, delete ~/.config/python-env-manager and ~/.local/share/python-env-manager manually."

test: ## Run all tests
	./tests/run_tests.sh

lint: ## Run linting checks
	pre-commit run --all-files

completion: ## Output shell completion script
	@cat scripts/utils/completion.sh

clean: ## Clean up build artifacts and temporary files
	rm -rf build/ dist/ *.egg-info .pytest_cache .coverage htmlcov
	find . -name "__pycache__" -type d -exec rm -rf {} +
	find . -name "*.pyc" -delete
