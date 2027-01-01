# Contributing to LostLink AI

## Setup
1. Fork and clone the repository.
2. Copy `.env.example` to `.env`.
3. Run `docker compose -f infra/docker-compose.yml up --build`.
4. Set `AI_ENABLED=false` for the backend to skip the model download.

## Workflow
1. Pick an issue and comment on it before starting.
2. Branch from `main`: `fix/short-name` or `feat/short-name`.
3. Keep one change per pull request and add tests for behavior changes.
4. Run `cd backend && python -m pytest` and `cd frontend && npm run build`.
5. Use clear commit messages, such as `fix: renormalise match weights`.
6. Open a pull request with `Closes #<issue>`.

## Rules
- Never commit secrets, `.env` files or real users' images.
- Report vulnerabilities privately (see [SECURITY.md](SECURITY.md)).
- Follow the [Code of Conduct](CODE_OF_CONDUCT.md).
- Contributions are licensed under the [MIT License](LICENSE).

Comment `/assign` on an issue to take it, or `/unassign` to drop it.
