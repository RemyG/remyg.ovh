# remyg.fr

A Jekyll blog using the Hydeout theme.

## Docker

With Docker and Docker Compose installed:

```sh
make build  # install locked dependencies and build production output into public/
make test   # build and run regression checks
make serve  # install dependencies and serve drafts at http://localhost:4000
make logs   # follow container logs
make clean  # stop containers and remove the Docker gem cache
```

If port 4000 is in use, run `JEKYLL_PORT=4001 make serve` instead.
The draft preview uses an isolated directory and does not change `public/`.

`make bundle` installs the dependencies without building the site. Docker uses
Ruby 3.4, as in CI, and stores its gems in a Docker volume. To intentionally
update dependencies, run `docker compose run --rm bundle bundle update` and
review the resulting `Gemfile.lock` changes.

## Local Ruby

With Ruby 3.4 and Bundler installed:

```sh
bundle install
bundle exec jekyll build
bundle exec ruby test/site_test.rb
bundle exec jekyll serve --drafts
```

Local builds use `_site/`; restart the server after changing `_config.yml`.
Jekyll uses the Paris timezone to keep date-based post URLs consistent.

GitLab CI builds with the committed lockfile, runs regression and internal-link
checks, and retains the generated site and nonblocking external-link report as
job artifacts.
