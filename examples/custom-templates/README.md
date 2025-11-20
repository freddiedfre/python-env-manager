# Custom Templates Example

This example demonstrates how to create and use your own project templates with PEM.

## Creating a Template
1.  Create a directory for your template (e.g., `my-template`).
2.  Add files you want to include (Makefile, requirements.txt, etc.).
3.  Use `{{PROJECT_NAME}}` placeholder in files for dynamic substitution.

## Using the Template
Currently, PEM supports built-in templates. To use a custom template, you can add it to `scripts/project-templates/` or modify `scripts/commands/init.sh` to accept a custom path.

*Future versions of PEM will support external template paths directly.*
