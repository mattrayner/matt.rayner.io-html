# Use mise, when installed, to provide the Node version pinned in .tool-versions
RUN := $(if $(shell command -v mise 2>/dev/null),mise exec --,)
GULP := $(RUN) ./node_modules/gulp-cli/bin/gulp.js

build-release:
	BASE_URL=https://matt.rayner.io/ $(GULP) release

build:
	$(GULP)

deploy: build-release
	# gulp keeps each source file's old timestamp, and `aws s3 sync` skips files whose size is unchanged
	# and whose timestamp is older, so refresh the HTML timestamps to make sure changed pages upload
	touch dist/*.html
	aws s3 --profile raynerdigital sync dist/ s3://matt.rayner.io
	aws s3 --profile raynerdigital mv s3://matt.rayner.io/about.html s3://matt.rayner.io/about
	aws cloudfront --profile raynerdigital create-invalidation --distribution-id E3HOG8IOQC2JWY \
			--paths '/' '/about' '/assets/images/*' '/assets/images/social/*' '/assets/images/employment/*' '/assets/images/favicon/*' \
					'/js/*' '/css/*' '/*.html' '/*.xml' '/*.pdf' '/*.jpg' '/*.png'

deploy-ci: build-release
	aws s3 sync dist/ s3://matt.rayner.io
	aws s3 mv s3://matt.rayner.io/about.html s3://matt.rayner.io/about
	aws cloudfront create-invalidation --distribution-id E3HOG8IOQC2JWY \
			--paths /assets/images/* /assets/images/social/* /assets/images/employment/* /assets/images/favicon/* /js/* /css/* /*.html /*.xml /*.pdf \
					/*.jpg /*.png /about /
