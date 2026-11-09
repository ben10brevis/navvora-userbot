# NAVVORA USERBOT

An independent Telegram userbot project based on [TgCatUB/CatUserBot](https://github.com/TgCatUB/catuserbot).

> **Project status:** Source import and deployment validation are in progress. Do not treat the deployment recipes below as verified until the corresponding runtime and provider configuration have been tested.

## Credits and licence

The upstream CatUserBot project is licensed under **GNU AGPL-3.0**. Preserve upstream copyright notices and the full licence when redistributing modified source. This repository is an independent fork and is not an official upstream release. Optional third-party plugins may have separate licences; review them individually.

## Deployment overview

This is a long-running Telegram client process. Use a worker/background process, not static hosting or short-lived serverless functions.

| Method | Intended use | Notes |
| --- | --- | --- |
| Docker / Docker Compose | Recommended portable deployment | Use persistent storage for data that must survive restarts |
| Ubuntu/Debian VPS | Recommended always-on deployment | Use a dedicated user and a process supervisor |
| Railway | Worker service | Check current plan limits and persistent storage |
| Render | Background Worker | Do not use a Static Site |
| Koyeb | Worker service | Confirm always-on support for the chosen plan |
| Fly.io | Continuously running Machine | Configure process and volumes only when needed |
| Northflank | Worker/combined service | No public HTTP port is needed unless the app serves HTTP |
| Heroku | Conditional | Use only if your account currently supports and permits a continuously running worker |
| Windows / WSL2 | Local testing | Not recommended for unattended 24/7 operation |

Provider features, pricing, sleep policies, and product names change. Confirm current provider documentation before deploying.

## Required configuration

The exact settings depend on the checked-out source revision and enabled plugins. Common upstream settings include:

- `APP_ID` and `API_HASH`: Telegram application credentials.
- `STRING_SESSION`: private Telegram account session; treat it like a password.
- `DATABASE_URL`: PostgreSQL URL when the selected configuration requires it.
- `TG_BOT_TOKEN`: optional assistant/inline bot token.
- `TZ`: timezone, for example `Asia/Kolkata`.
- Optional API keys and plugin settings described in `sample_config.py` and `exampleconfig.py`.

Never commit secrets, session strings, database URLs, or private IDs. Use each platform's secret/environment-variable settings.

## Docker

After the Dockerfile and runtime entry point have been validated for the selected commit:

```bash
docker build -t navvora-userbot .
docker run -d --name navvora-userbot --restart unless-stopped --env-file .env navvora-userbot
docker logs -f navvora-userbot
```

Keep `.env` out of Git. Mount persistent storage for any local state that must survive container replacement.

## Docker Compose

Review the Compose file and replace all example database credentials with strong private values before starting:

```bash
docker compose up -d --build
docker compose logs -f
```

Use named volumes for database data. Do not run `docker compose down -v` unless you intend to remove the volumes.

## Ubuntu / Debian VPS

Install the runtime prerequisites, clone the repository, create a virtual environment, install dependencies, and configure secrets outside the repository:

```bash
sudo apt update
sudo apt install -y git python3 python3-venv python3-pip
git clone https://github.com/ben10brevis/navvora-userbot.git
cd navvora-userbot
python3 -m venv .venv
. .venv/bin/activate
python -m pip install --upgrade pip
pip install -r requirements.txt
```

Verify the current entry point before starting. The upstream revision inspected for this fork uses `python3 -m userbot`. For unattended operation, run under a dedicated unprivileged account and configure a systemd service with restart behavior.

## Railway

1. Create a project from this GitHub repository.
2. Configure a continuously running service using the validated Dockerfile or Python start command.
3. Add required settings through the service Variables/Secrets UI.
4. Attach PostgreSQL only if required by the chosen configuration.
5. Do not configure an HTTP port or web health check unless the application actually provides an HTTP endpoint.
6. Inspect deployment logs and ensure only one process is using the Telegram session.

Docs: [Railway documentation](https://docs.railway.com/).

## Render

1. Create a **Background Worker** from this repository.
2. Choose Docker or the supported Python build method.
3. Set the start command to the verified application entry point (upstream currently uses `python3 -m userbot`).
4. Add secrets in the Render environment settings.
5. Attach PostgreSQL only if required.
6. Review worker logs after deployment.

Do not deploy this long-running process as a Static Site.

Docs: [Render Background Workers](https://render.com/docs/background-workers).

## Koyeb

Create a Worker service from the repository, select the supported build method, configure the verified start command and environment secrets, and confirm that the selected plan supports a continuously running process.

Docs: [Koyeb documentation](https://www.koyeb.com/docs).

## Fly.io

Use a continuously running Machine. Review `fly.toml`, remove HTTP service configuration if the application does not listen on a web port, and add secrets using the platform's secrets command. Provision a volume only when local state requires persistence.

Typical commands after configuring the app:

```bash
fly secrets set APP_ID=... API_HASH=... STRING_SESSION=...
fly deploy
fly logs
```

Never put real credentials in `fly.toml`.

Docs: [Fly.io Machines](https://fly.io/docs/machines/).

## Northflank

Create a service from the Git repository and configure it as a worker/combined service using the verified Dockerfile or start command. Store credentials in Northflank's secret settings. Avoid public HTTP ports unless an actual HTTP endpoint exists.

Docs: [Northflank documentation](https://northflank.com/docs/).

## Heroku (conditional)

Use Heroku only if your account and the current Heroku product support a continuously running worker and the associated cost is acceptable. Configure a worker process (for example, `worker: python3 -m userbot` in a `Procfile`), add secrets using Config Vars, and run one worker. Do not assume free always-on hosting.

Docs: [Heroku Dev Center](https://devcenter.heroku.com/).

## Windows / WSL2

WSL2 with Ubuntu can be used for local development and testing. Install Python, create a virtual environment, install dependencies, and keep secrets in a private local environment file. For reliable always-on use, prefer a VPS or an always-on worker service.

## Operations and safety

- Run only one active process per Telegram session to avoid session conflicts and duplicate actions.
- Rotate credentials immediately if they are exposed.
- Back up required database and persistent plugin data.
- Review optional external plugins before enabling them; plugins run with the userbot's permissions.
- Use only your own account and respect Telegram's Terms of Service. Do not use the project for unsolicited bulk messaging, spam, harassment, or bypassing platform safeguards.

## Troubleshooting

| Issue | Check |
| --- | --- |
| Session/authentication error | Confirm API ID/hash and generate a session securely |
| Database error | Check URL, credentials, network access, and database availability |
| Container exits | Inspect logs, missing settings, dependencies, and entry point |
| Worker sleeps | Check provider plan and worker policy |
| Duplicate activity | Ensure only one process uses the session |
| Missing plugin dependency | Install its documented system package/Python dependency |

## Upstream

- Original source: [TgCatUB/catuserbot](https://github.com/TgCatUB/catuserbot)
- Licence: AGPL-3.0; see [LICENSE](LICENSE).
- Preserve all original notices and comply with the licence when distributing modified versions.
