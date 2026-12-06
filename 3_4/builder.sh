#!/usr/bin/env bash

# Exit immediately if any command fails, an unset variable is used, or a pipe fails
set -euo pipefail

# 1. Validate input parameters
if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <github-repo> <dockerhub-repo>"
    echo "Example: $0 sudzp/resize sudz/resize:latest"
    exit 1
fi

GITHUB_REPO="$1"
DOCKERHUB_REPO="$2"

# Allow passing either "username/repo" 

GITHUB_URL="https://github.com/${GITHUB_REPO}.git"


# Create a temporary directory and ensure it gets deleted when the script exits
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

echo "1. Cloning $GITHUB_URL into temporary directory..."
git clone --depth 1 "$GITHUB_URL" "$WORK_DIR/repo"

echo "2. Verifying Dockerfile exists in root..."
if [ ! -f "$WORK_DIR/repo/Dockerfile" ]; then
    echo "Error: No Dockerfile found in the root of $GITHUB_REPO"
    exit 1
fi

echo "3. Building Docker image ($DOCKERHUB_REPO)..."
docker build -t "$DOCKERHUB_REPO" "$WORK_DIR/repo"


echo "4. Docker Login Docker Hub..."
docker login --username "$DOCKER_USER" --password-stdin <<< "$DOCKER_PWD"

echo "5. Pushing image to Docker Hub..."
docker push "$DOCKERHUB_REPO"

echo "Success! Image published to $DOCKERHUB_REPO"
