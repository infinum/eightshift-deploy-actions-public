# WordPress deploy actions

This repository contains the GitHub actions for deploying WordPress projects.

To use these actions, you need to create a new workflow in your project. You can do that by creating a new YAML (`.yml`) file in the `.github/workflows` directory.

Depending on the type of the project and infrastructure, you can choose to deploy using SSH or Docker.

Standard projects contains workflows that can be find in the `examples` directory:

- `ci.yml` - runs checks on the project (e.g. linters, unit tests, ...)
- `deploy.yml` - deploys the project on the server based on the selected environment and branch.
- `rollback.yml` - rollback the project to the previous release.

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
- [Lint - PHP - CS](.github/actions/lint/php-cs)
- [Lint - PHP](.github/actions/lint/php-stan)
- [Plugins - Install](.github/actions/plugins/install)
- [Plugins - Core plugins](.github/actions/plugins/install-core)
- [Plugins - Eightshift plugins](.github/actions/plugins/install-eightshift)
- [Plugins - Paid plugins](.github/actions/plugins/install-paid)
- [Set cache](.github/actions/set/cache)
- [Set correct folder/file permissions](.github/actions/set/permissions)
- [Set special constants](.github/actions/set/special-constants)
- [Set version - plugin](.github/actions/set/version-plugin)
- [Set version - theme](.github/actions/set/version-theme)
- [Setup theme from submodule](.github/actions/setup/theme-from-submodule)
- [Setup theme or plugin](.github/actions/setup/theme-or-plugin)
- [Setup WordPress](.github/actions/setup/wordpress)
- [Setup WordPress - plugins](.github/actions/setup/wordpress-plugins)
- [Slack - notification](.github/actions/slack-notification)
- [SSH - release cleanup](.github/actions/ssh/releases-cleanup)
- [SSH - rollback](.github/actions/ssh/rollback)
- [SSH - server deploy](.github/actions/ssh/server-deploy) - `POST_SYMLINK_COMMANDS` run on the server with `eval` and stdin closed, so `$VAR` and `$(...)` expand on the server, not on the runner (for example `$GITHUB_SHA` is empty there).
- [SSH - server deploy - self-hosted runner](.github/actions/ssh/server-deploy-self-hosted-runner)
- [SSH - setup](.github/actions/ssh/setup) - writes the job-scoped SSH config used by the other SSH actions. With `SERVER_KNOWN_HOSTS` set, only those host keys are trusted (`StrictHostKeyChecking yes`). Without it, the host key is not verified (and a warning is printed when SSM is not used).

## Versioning

Reference the actions by a release tag (for example `@v1.2.3`), never by a branch such as `main`. A branch can change at any time, a tag is a fixed version. The workflow examples use `@main` only so they are easy to copy. Replace it with the release tag in your project.

Release procedure: actions in this repository call each other, so before tagging, the nested refs are rewritten to the release tag with `sd`:

```bash
fd -e yml . .github/actions -x sd 'infinum/eightshift-deploy-actions-public/(\.github/actions/[^@\s]+)@[^\s]+' 'infinum/eightshift-deploy-actions-public/$1@<tag>'
```

## Protecting production

Set up the `production` environment in the project's GitHub settings (Settings > Environments):

- Add required reviewers, so a production deploy needs an approval.
- Add a deployment branch policy that allows only `main`.
- Store the server, database and salt secrets as environment secrets of that environment, not as repository secrets, so only jobs that target the environment can read them.

The workflow examples also skip the whole run when `production` is selected on a branch other than `main`.
