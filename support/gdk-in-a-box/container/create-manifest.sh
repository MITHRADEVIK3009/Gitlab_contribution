#!/bin/bash

usage() {
  echo "Error: ${1}"

  echo "Usage: ${0} <manifest name>"
}

if [ -z "${1}" ]; then
  usage "Must specify manifest name as first arg"
fi

MANIFEST_NAME=$1
if [[ -n $CI_REGISTRY_IMAGE ]]; then
  MANIFEST_NAME="$CI_REGISTRY_IMAGE/$MANIFEST_NAME"
fi

echo "Creating manifest with name: ${MANIFEST_NAME}"
echo "Docker image name: ${DOCKER_IMAGE_NAME}"

docker manifest create "$MANIFEST_NAME" \
  --amend "$MANIFEST_NAME-arm64" \
  --amend "$MANIFEST_NAME-amd64"

echo "Pushing manifest..."
docker manifest push "$MANIFEST_NAME"

# check to see if DOCKER_IMAGE_NAME contains 'latest'
# if it doesn't - then create a manifest with ${MANIFEST_NAME}-${CI_COMMIT_SHORT_SHA}

if [[ ! "$DOCKER_IMAGE_NAME" =~ "latest" ]]; then
  echo "Creating additional manifest with commit SHA..."
  docker manifest create "${MANIFEST_NAME}-${CI_COMMIT_SHORT_SHA}" \
    --amend "${MANIFEST_NAME}-arm64" \
    --amend "${MANIFEST_NAME}-amd64"

  echo "Pushing additional manifest..."
  docker manifest push "${MANIFEST_NAME}-${CI_COMMIT_SHORT_SHA}"
fi
