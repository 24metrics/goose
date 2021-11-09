#!/bin/bash

set -e +o pipefail

if [[ -z $CIRCLE_PULL_REQUEST ]]; then
  echo "Skipping canary build. Not a Pull Request"
  exit 0
fi

echo CIRCLE_PULL_REQUEST=$CIRCLE_PULL_REQUEST
CIRCLE_PR_NUMBER=$(echo $CIRCLE_PULL_REQUEST | awk -F/ '{print $NF}')
echo CIRCLE_PR_NUMBER=$CIRCLE_PR_NUMBER

labels=$(curl -H "Authorization: token ${GITHUB_API_TOKEN}" -X GET https://api.github.com/repos/${GITHUB_REPO}/pulls/${CIRCLE_PR_NUMBER} | jq -r '.labels[].name')

if [[ $(echo $labels | grep $CANARY_LABEL | wc -l) -eq 1 ]]; then
    export VERSION=canary-pr-${CIRCLE_PR_NUMBER}-$(git describe --tags --always)
    echo "Building canary image $VERSION"
    bash .circleci/docker.sh
    curl -X POST -H "Authorization: token ${GITHUB_API_TOKEN}" \
        -d "{\"body\": \"Docker image **${DOCKER_REPO}:${VERSION}** is now ready for deployment!\"}" \
          https://api.github.com/repos/${GITHUB_REPO}/issues/${CIRCLE_PR_NUMBER}/comments
else
    echo "Canary build skipped."
fi
