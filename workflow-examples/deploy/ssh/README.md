### Deploy using SSH

Deploys the project to the selected environment, from the selected branch. Dropdowns are set up for picking branches and environments for ease of use.

This deployment method uses SSH to connect to the server and deploy the project.

- `infinum-project-with-submodule-theme.yml` - deploys the project with the submodule theme (used for internal projects like Infinum Alliance, Academy, Learn, ... that use the submodule theme from the Infinum theme repository).
- `plugin-project-self-hosted-runner.yml` - deploys a plugin project with a self-hosted runner.
- `plugin-project.yml` - deploys a plugin project.
- `theme-project-self-hosted-runner.yml` - deploys a theme project with a self-hosted runner.
- `theme-project.yml` - deploys a theme project.

#### Self-hosted runner examples and secrets

The release artifact built in the `build-and-push` job does not contain any secrets: `.env` is excluded from the zip, and the artifact is kept for 1 day only. The `.env` file is written in the `deploy` job (on the self-hosted runner) and passed to the deploy action with the `ENV_FILE` input. The action uploads it to the server and installs it as `.env` in the new release before the `current` symlink is switched. The deploy action removes the file from the runner in a final step that runs also when the deploy fails. The artifact expires after 1 day, so if you re-run the `deploy` job more than a day later it fails because the artifact is gone. Re-run the whole workflow instead.
