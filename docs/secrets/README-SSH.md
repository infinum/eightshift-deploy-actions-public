# Secrets - SSH

In order to use the deploy action using SSH, a few secrets must be added to the repository using GitHub repository secrets.

## Env secrets/variables vs Repository secrets/variables

GitHub offers two types of secrets: variables and secrets. The difference between them is that variables are visible in the logs and in the GUI, while secrets are not. Once set, secrets can't be viewed again.

Also GitHub offers two types of usage for secrets: repository secrets and environment secrets. The difference between them is that repository secrets are available to all workflows in the repository, while environment secrets are available only to the workflows in the environment and this environment is defined in the workflow file.

When setting up secrets, make sure to use environment secrets and make sure you add them to the correct location and correct type based on the sensitivity of the data and the usage.

### Organization secrets

_Responsible person: DevOps or TL_

The following secrets are added to the Infinum organization and are shared across all repositories in the organization. You do not need to be added to projects but you must ask your TL for this secret to allow it on your project.

- `WORDPRESS_GH_ACTIONS` - used for authenticating to GitHub repositories.

### Server secrets

_Responsible person: DevOps or TL + Developer_
Secret type: `Environment secret`.

- `SERVER_SSH_KEY` - used for the authentication to the server (private key).
- `SERVER_USER` - username to connect to the server.
- `SERVER_HOST` - hostname to connect to the server.
- `SERVER_PORT` - port to connect to the server.
- `SERVER_ROOT` - path to the project on the server where the project will be deployed, without a trailing slash. A relative path such as `www/test.com` starts in the home directory of the SSH user, so `~/www/test.com` is the same path. An absolute path such as `/var/www/test.com` also works. Use `~` to deploy into the home directory itself. The path is used as written: `~user`, `$VAR` and backticks are not expanded. The actions stop with an error when the value contains them, when it is empty (for example when the secret is missing) or `~/`, and when it starts with `-`.
- `SERVER_KNOWN_HOSTS` - optional but recommended. The server's SSH host key, in `known_hosts` format. When it is set, the deploy only connects to a server that presents this key. When it is empty, the host key is not verified. Without SSM, the actions also print a warning.

  Generate it with `ssh-keyscan -t ed25519 -p <port> <host>`. For a port other than 22, the lines must use the `[host]:port` form (`ssh-keyscan` prints them that way). Before you save it, check the fingerprint. Print the fingerprint of the scanned key with `ssh-keyscan -t ed25519 -p <port> <host> | ssh-keygen -lf -` and compare it with the output of `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` run on the server.

  When you connect through AWS SSM (`SERVER_HOST` is an instance ID such as `i-...` or `mi-...`), the known_hosts lines must be keyed by that instance ID, for example `i-0123456789abcdef0 ssh-ed25519 AAAA...`. For a port other than 22, the entry is `[i-0123456789abcdef0]:<port>`. Lines keyed by the server's DNS name do not match.

  Only these lines are trusted. The runner's own `known_hosts` files (`~/.ssh/known_hosts` and `/etc/ssh/ssh_known_hosts`) are ignored, and SSHFP records in DNS (`VerifyHostKeyDNS`) are not used. On OpenSSH 8.5 and later, a `KnownHostsCommand` from the runner's SSH config is ignored too; on older versions it still applies, so do not set one on a self-hosted runner. Update the secret when the server's host keys change.

### Database secrets

_Responsible person: DevOps or TL + Developer_
Secret type: `Environment secret`.

- `DB_NAME` - database name.
- `DB_USER` - database username.
- `DB_PASSWORD` - database password.
- `DB_HOST` - database host (usually `localhost:3306`).

### Salt secrets

_Responsible person: DevOps or TL + Developer_
Secret type: `Environment secret`.

You can generate the salts on the [WordPress Salt Generator](https://api.wordpress.org/secret-key/1.1/s) and add them as secrets.

- `AUTH_KEY`
- `SECURE_AUTH_KEY`
- `LOGGED_IN_KEY`
- `NONCE_KEY`
- `AUTH_SALT`
- `SECURE_AUTH_SALT`
- `LOGGED_IN_SALT`
- `NONCE_SALT`
- `WP_CACHE_KEY_SALT` - used for caching. This salt is not in the default generator output. Make sure you generate it manually.

#### Rotating salts

Rotating the salts invalidates the existing login cookies, but the stored session tokens stay in the database. A rollback brings back a release whose `.env` has the old salts, and that makes the old cookies valid again. When you rotate the salts, also destroy all sessions on the server:

```bash
wp user list --field=ID | xargs -n 1 wp user session destroy --all

# multisite
wp user list --network --field=ID | xargs -n 1 wp user session destroy --all
```

### Other secrets

_Responsible person: DevOps or TL + Developer_
Secret type: `Repository/Environment secret` based on the usage.

- `SLACK_WEBHOOK` - webhook for the Slack notifications (ask your TL for this secret).
- `BUGSNAG_API_KEY` - API key for the Bugsnag notifications (ask your TL for this secret).

### Adding custom secrets in the deploy process

_Responsible person: DevOps or TL + Developer_
Secret type: `Repository/Environment secret` based on the usage.

To add custom secrets in the deploy process add a custom step after the `Setup WordPress` step in the deploy action. Keep in mind that the value is always wrapped in single quotes.

```yaml
	- name: Setup custom secrets as environment variables
		shell: bash
		run: |
			php wp-cli.phar config set S3_UPLOADS_BUCKET_URL '${{ secrets.S3_UPLOADS_BUCKET_URL }}'
			php wp-cli.phar config set S3_UPLOADS_BUCKET '${{ secrets.S3_UPLOADS_BUCKET }}'

			# if you need boolean value use --raw flag
			php wp-cli.phar config set QM_DB_SYMLINK false --raw
			...
```
