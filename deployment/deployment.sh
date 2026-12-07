#!/usr/bin/env bash

CONTAINER_NAME="website"
DOCKER_HUB_IMAGE="jlpatel/project6:latest"

docker stop $CONTAINER_NAME 2>/dev/null && docker rm $CONTAINER_NAME || true

docker pull $DOCKER_HUB_IMAGE

docker run -d --restart unless-stopped -p 80:80 --name $CONTAINER_NAME $DOCKER_HUB_IMAGE