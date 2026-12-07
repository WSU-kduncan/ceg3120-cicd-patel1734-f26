#!/usr/bin/env bash

CONTAINER_NAME="website"
DOCKER_HUB_PROJECT="jlpatel/project6:latest"

docker stop $CONTAINER_NAME && docker rm $CONTAINER_NAME

docker pull $DOCKER_HUB_PROJECT

docker run -d --restart unless-stopped -p 80:80 --name $CONTAINER_NAME $DOCKER_HUB_PROJECT