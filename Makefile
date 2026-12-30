# -----------------------------------------------------------------
#        Main targets
# -----------------------------------------------------------------

.PHONY: help bundle build test serve logs clean html

## Show this help
help:
	@awk '/^#/{c=substr($$0,3);next}c&&/^[[:alpha:]][[:alnum:]_-]+:/{print substr($$1,1,index($$1,":")),c}1{c=0}' $(MAKEFILE_LIST) | column -s: -t

## Install locked Ruby dependencies
bundle:
	docker compose run --rm bundle

## Run Jekyll build
build: bundle
	docker compose run --rm build

## Build and run regression checks
test: build
	docker compose run --rm build bundle exec ruby test/site_test.rb /tmp/jekyll-output

## Serve Jekyll
serve: bundle
	docker compose up -d serve

## Follow logs of docker services
logs:
	docker compose logs -f

## Cleanup containers and attached volumes
clean:
	docker compose down --volumes --remove-orphans

html:
	npx html-validate "_site/**/*.html" 2>&1 | tee html-validation-report.txt || true