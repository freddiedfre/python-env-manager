# Multi-Project Setup Example

This example shows how to manage multiple related projects (a monorepo style) using PEM.

## Structure
- `backend/`: FastAPI service.
- `frontend/`: React/Next.js app (managed separately, but co-located).
- `data-pipeline/`: Python data processing scripts.

## Workflow
1.  **Backend**: `pem init backend web`
2.  **Data Pipeline**: `pem init data-pipeline data-science`
3.  **Shared Config**: Use a workspace-level configuration file.

## Workspace Config
See `workspace-config.json` for an example of how to track multiple projects.
