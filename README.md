# WordPress deploy actions

This repository contains the GitHub actions for deploying WordPress projects.

To use these actions, you need to create a new workflow in your project. You can do that by creating a new YAML (`.yml`) file in the `.github/workflows` directory.

Depending on the type of the project and infrastructure, you can choose to deploy using SSH or Docker.

Copy a workflow from the [`workflow-examples`](workflow-examples) directory and adjust it to the project. A standard project has three workflows:

- CI - runs checks on the project (for example linters and unit tests).
- Deploy - deploys the project to the server, based on the selected environment and branch.
- Rollback - rolls the project back to a previous release.

## Documentation

Documentation SSH:

- [Server setup - SSH](docs/server-setup/README-SSH.md)
- [Secrets - SSH](docs/secrets/README-SSH.md)

Documentation Docker:

- [Docker setup](docker)
- [Server setup - Docker](docs/server-setup/README-DOCKER.md)
- [Secrets - Docker](docs/secrets/README-DOCKER.md)

## Workflow examples

- [Bundle artifact](workflow-examples/bundle-artifact)
- [Bundle release](workflow-examples/bundle-release)
- [CI](workflow-examples/ci)
- [Deploy - Docker](workflow-examples/deploy/docker)
- [Deploy - SSH](workflow-examples/deploy/ssh)
- [Rollback - Docker](workflow-examples/rollback/docker)
- [Rollback - SSH](workflow-examples/rollback/ssh)

## GitHub Actions

- [Clean up - project](.github/actions/cleanup/project)
- [Clean up - root](.github/actions/cleanup/root)
- [Docker - build and push](.github/actions/docker/build-push)
- [Lint - Assets](.github/actions/lint/assets)
- [Lint - Composer](.github/actions/lint/composer) - sets up PHP, installs Composer dependencies and runs `composer run test`.
- [Lint - Node](.github/actions/lint/node) - installs Bun and runs `bun install`, `bun run build` and `bun run test`.
- [Lint - PHP - CS](.github/actions/lint/php-cs)
- [Lint - PHP](.github/actions/lint/php-stan)
- [Plugins - Install](.github/actions/plugins/install)
- [Plugins - Core plugins](.github/actions/plugins/install-core)
- [Plugins - Eightshift plugins](.github/actions/plugins/install-eightshift)
- [Plugins - Paid plugins](.github/actions/plugins/install-paid)
- [Set Bugsnag sourcemaps](.github/actions/set/bugsnag-sourcemaps)
- [Set cache](.github/actions/set/cache)
- [Set Composer install](.github/actions/set/composer-install)
- [Set correct folder/file permissions](.github/actions/set/permissions)
- [Set env file](.github/actions/set/env)
- [Set special constants](.github/actions/set/special-constants)
- [Set version - plugin](.github/actions/set/version-plugin)
- [Set version - theme](.github/actions/set/version-theme)
- [Setup theme from submodule](.github/actions/setup/theme-from-submodule)
- [Setup theme from submodule - legacy](.github/actions/setup/theme-from-submodule-legacy)
- [Setup theme or plugin](.github/actions/setup/theme-or-plugin)
- [Setup theme or plugin - legacy](.github/actions/setup/theme-or-plugin-legacy)
- [Setup WordPress](.github/actions/setup/wordpress)
- [Setup WordPress - legacy](.github/actions/setup/wordpress-legacy)
- [Setup WordPress - plugins](.github/actions/setup/wordpress-plugins)
- [Slack - notification](.github/actions/slack-notification)
- [SSH - release cleanup](.github/actions/ssh/releases-cleanup)
- [SSH - rollback](.github/actions/ssh/rollback)
- [SSH - server deploy](.github/actions/ssh/server-deploy) - `POST_SYMLINK_COMMANDS` run on the server with `eval` and stdin closed, so `$VAR` and `$(...)` expand on the server, not on the runner (for example `$GITHUB_SHA` is empty there). `SERVER_ROOT` is no longer passed through a shell, so `~user/...` and `$VAR` are rejected instead of expanded (a leading `~/` still works). An empty `SERVER_ROOT` (for example a missing secret), `~/` or a value that starts with `-` also fails; use `~` to deploy into the SSH user's home directory. `RELEASES_FOLDER` must be a plain relative path. These rules apply to all SSH actions.
- [SSH - server deploy - self-hosted runner](.github/actions/ssh/server-deploy-self-hosted-runner) - `POST_SYMLINK_COMMANDS` behave the same as in server deploy (run on the server with `eval`, so `$VAR` and `$(...)` expand there, not on the runner).
- [SSH - setup](.github/actions/ssh/setup) - writes the job-scoped SSH config used by the other SSH actions. With `SERVER_KNOWN_HOSTS` set, only those host keys are trusted (`StrictHostKeyChecking yes`; the runner's `known_hosts` files, SSHFP records in DNS and, on OpenSSH 8.5 and later, a `KnownHostsCommand` are ignored). Without it, the host key is not verified (and a warning is printed when SSM is not used).

## Reusable workflows

- [Deploy to ECS service](.github/workflows/deploy-ecs-task-definition.yml)
- [Rollback ECS service](.github/workflows/rollback-ecs-service.yml)

## Versioning

Reference the actions by a release tag (for example `@2.1.2`), never by a branch such as `main`. A branch can change at any time, a tag is a fixed version. The workflow examples carry the release tag they ship with, because they are rewritten at release time. Keep a tag when you copy them, never switch it to a branch.

Release procedure: actions and workflows in this repository call each other, so before tagging, the refs to this repository's actions and workflows in `.github`, the workflow examples, `README.md` and `docs` are rewritten to the release tag with `rg` and `sd`. The command replaces whatever ref they carry: `@main`, a release candidate such as `@2.2.0-rc.1`, or the previous release. Set `tag` to the new release tag:

```bash
tag=2.2.0
rg -l 'eightshift-deploy-actions-public/\.github/(actions|workflows)/[^@\s]+@' .github workflow-examples README.md docs \
  | xargs sd '(infinum/eightshift-deploy-actions-public/\.github/(?:actions|workflows)/[^@\s"]+)@[^\s"]+' "\${1}@$tag"
rg -o --no-filename 'eightshift-deploy-actions-public/\.github/(actions|workflows)/[^@\s]+@[^\s"]+' .github workflow-examples README.md docs \
  | rg -v "@$tag\$" || echo "All refs point at $tag."
fd -e yml . .github workflow-examples -x yq '.' {} > /dev/null
```

The third command lists any ref that still points elsewhere, and the last line checks that every YAML file still parses.

## Protecting production

Set up the `production` environment in the project's GitHub settings (Settings > Environments):

- Add required reviewers, so a production deploy needs an approval.
- Add a deployment branch policy that allows only `main`.
- Store the server, database and salt secrets as environment secrets of that environment, not as repository secrets, so only jobs that target the environment can read them.

The workflow examples also skip the whole run when `production` is selected on a branch other than `main`.
