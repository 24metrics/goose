#!/bin/bash

set -e +o pipefail

if [[ -z $DOCKER_FILE ]]; then
  echo "DOCKER_FILE env is not set"
  exit 1
fi

docker login -u _json_key -p "${GCLOUD_SERVICE_KEY}" eu.gcr.io
docker build -t ${DOCKER_REPO}:${VERSION} -f ${DOCKER_FILE} .
docker push ${DOCKER_REPO}:${VERSION}
docker tag ${DOCKER_REPO}:${VERSION} ${DOCKER_REPO}:latest
docker push ${DOCKER_REPO}:latest

curl -X POST -H 'Content-type: application/json' \
      -d "{\"text\":\":docker: Docker image ${DOCKER_REPO}:${VERSION} is now ready for deployment! Check the <$CIRCLE_BUILD_URL|build status>.\"}" $SLACK_WEBHOOK
