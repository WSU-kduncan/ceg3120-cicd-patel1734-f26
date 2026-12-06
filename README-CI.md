# CI

## Part 1

### Website Content

The site in `web-content/` was generated with Claude Opus 5.5 based on a website I previously designed for a Sinclair class last year.

Prompts used:

1. Build a minimalistic example website with a minimum of two HTML files—including an index.html and others, as well as a minimum of one CSS file. Look in `~/Documents/School/Sinclair/Spring 2025/CIS 1350/Final Project` and make a simple website around the places I've traveled to. Don't include anything personal, just a collage of the different places and some fun facts with it.

2. Make the Sarasota image on the index page source from CSS like the rest of them. Review the HTML/CSS code and make sure everything is clean and consistent and nothing weird lingering behind. Don't touch the image files themselves.

### Dockerfile

The `Dockerfile` pulls from the `httpd` image on Docker Hub, version 2.4. According to the `httpd` documentation, `/usr/local/apache2/htdocs/` is the default path that HTML is served from, so the HTML files are copied from there.

In order to build the `Dockerfile`, the current directory must be the `web-content` directory.

### Building and Pushing to Docker Hub

1. When building locally with the intent to push to Docker Hub, use your repository's name and run `docker build -t <repository name>:<tag> .`. I built this by running `docker build -t jlpatel/project6:0.1 .`. I chose to tag it with `0.1` to denote the version.

2. To push this to Docker Hub, run `docker push <repository name>:<tag>`. I pushed this by running `docker push jlpatel/project6:0.1`.

### Pulling

1. Pull the image: `docker pull jlpatel/project6:0.1`

2. To run the image, make sure that port `80` from the container is exposed to the host operating system. I ran `docker run -d -p 80:80 --name test jlpatel/project6:0.1`, which binded port `80` on my host machine to port `80` on the container. It also named the container `test`, so it was easy from me to remove it once I was done testing by running `docker stop test && docker rm test`.

### Proof

* Website appearing in browser window on `localhost` port `80` (no port shown in screenshot due to `80` being automatically truncated by Chrome): ![Website appearing in browser from localhost](images/localhost_running.png)

* Docker process running: ![docker ps](images/docker_ps.png)

### Citations

* `docker build image in current dir` using Google AI Mode.

* `docker push image` using Google AI Mode.

* `docker port mapping cli` using Google AI Mode.

## Part 2

### Configuring GitHub Repository Secrets

#### Create personal access token in Docker Hub

1. Navigate to Docker Hub.

2. Click on the profile picture in the top right, select `Account settings`, then select `Personal access tokens` in the left menu bar.

3. Click `Generate new token`.

4. Add a description, such as `GitHub Actions for CEG 3120`.

5. Add an expiration date. I set December 25, 2026 as the expiration for my token based on it not being needed after the class completes.

6. Set the access permissions to `Repo Read & Write`, which grants read and write access to the Docker Hub repository. `Repo Read, Write, Delete` is unnecessary as the GitHub Action should not be deleting images from the repository.

7. Click `Generate`.

8. Copy the personal access token displayed and store it temporarily in a safe place. This token is not retrievable from Docker Hub after generation.

#### Adding repository secret to GitHub repository

1. Open your GitHub repository.

2. Navigate to `Settings` in the top menu bar. Then, under `Secrets and variables` in the bottom left menu bar, select `Actions`.

3. Under the `Repository secrets` section, click `New repository secret`.

4. In the `Name` field, enter `DOCKER_USERNAME`.

5. In the `Secret` field, enter your Docker Hub username. For example, my username is `jlpatel`.

6. Press `Add secret`.

7. Repeat steps 3–6, substituting the `Name` field for `DOCKER_TOKEN`, and the `Secret` field with the personal access token generated earlier.

8. Delete the personal access token from your local machine.

#### Secrets set for this project

I set the `DOCKER_USERNAME` secret to `jlpatel` and the `DOCKER_TOKEN` secret to my personal access token acquired from Docker Hub. These are the only secrets I have configured. I also have an environment variable configured, `DOCKER_HUB_REPO`, which is the name of the repository in my Docker Hub account that the GitHub Action is pushing to.

### CI with GitHub Actions

GitHub Actions operate based on workflows, which are YAML files that define automated processes to run based on a trigger.

The workflow trigger in `.github/workflows/deploy-docker-image.yaml` is a push to the main branch defined in:
```yaml
on:
  push:
    branches: [main]
```

There are 5 workflow steps:

1. `Checkout repo to runner`: Clones the current GitHub repository to the GitHub Action virtual environment running the job.

2. `Login to Docker Hub`: Logs into Docker Hub using the `DOCKER_USERNAME` and `DOCKER_TOKEN` secret variables created in the repository.

3. `Setup QEMU`: Creates an emulator using QEMU that emulates different CPU architectures, like x86-64 (AMD64) and AArch64 (ARM64). AMD64 is the predominate architecture used on most desktops and servers, whereas ARM64 is used on lower powered devices like smartphones, but is increasingly used in desktop applications (see [Apple silicon](https://en.wikipedia.org/wiki/Apple_silicon) and [RTX Spark](https://en.wikipedia.org/wiki/Nvidia_RTX_Spark)) and cloud environments (see [AWS Graviton](https://en.wikipedia.org/wiki/AWS_Graviton)). This action allows for Docker to build for multiple CPU architectures, rather than the architecture the runner is currently using.

4. `Setup Docker Buildx`: Creates a Docker build environment. `buildx` is used over `build` due to support for multi-platform architectures, which we are using for this image.

5. `Build and push to Docker Hub`: Uses the Docker build environment to build the image using the tag specified in `tags`, and then pushes the image to Docker Hub, specified in `push: true`. This step also builds the image for multiple platforms, specified in `platforms`, which is currently AMD64 and ARM64.

### Testing & Validation



### Proof

* Repository secrets page shows `DOCKER_USERNAME` and `DOCKER_TOKEN`: ![repo secrets](images/secrets.png)

* Repository environment variable shows `DOCKER_HUB_REPO` existing: ![env variable](images/environment_variable.png)

* GitHub Action build succeeding on commit `37d5a60b4f5c97bc4c0ed40d417cab20f06fd437`: ![GH Action build](images/action_build_success.png)

* GitHub Action not running on `test-branch` branch since the checks image and `0/1` are not being displayed on the most recent commit: ![no check on commit](images/commits_on_test-branch.png)

### Citations

* https://docs.github.com/en/actions/get-started/quickstart

* https://docs.docker.com/build/ci/github-actions/manage-tags-labels/

* `docker buildx and login to docker hub` using Google AI Mode.

* https://github.com/pattonsgirl/CEG3120/blob/main/Projects/Project6/sample-workflows/docker-workflow-v2.yml

* https://docs.github.com/en/actions/tutorials/publish-packages/publish-docker-images

* `can i use a symlink in git` using Google AI Mode.

* https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-variables#using-the-vars-context-to-access-configuration-variable-values

* `github docker push action warning about unexpected input dockerfile` using Google AI Mode.