#!/bin/sh

set -e

# Releases a patch version to the `latest` dist-tag from the default branch:
# bumps the version with standard-version (which also generates the CDN
# packages via the `postbump` hook) and pushes the release commits and tag.
# Publishing to npm happens in a separate workflow job (see
# .github/workflows/publish.yml). Feature-branch prereleases use the
# "publish alpha to npm" workflow (.github/workflows/publish-alpha.yml).

current_branch=$(git rev-parse --abbrev-ref HEAD)
default_branch=$(git remote show origin | sed -n '/HEAD branch/s/.*: //p')

if [ "$current_branch" != "$default_branch" ]; then
  echo "Releases must run from $default_branch (alpha: use publish-alpha.yml)"
  exit 1
fi

npm run standard-version -- --release-as patch

version=$(node -p "require('./package.json').version")

# Push the release commits and the tag in one atomic call, so either both land
# or neither does. A commit on the default branch without its tag would make
# "Re-run failed jobs" bump the version again.
git push --atomic origin HEAD "v$version"

# Expose the new version to later workflow jobs.
if [ -n "$GITHUB_OUTPUT" ]; then
  echo "version=$version" >> "$GITHUB_OUTPUT"
fi
