# CI

## Continuous Integration Project Overview

The goal of this project is to use continuous integration to automatically build and deploy software.

### Tools used in this project:

* **GitHub**: GitHub is the hosting platform for the CICD repository.
* **GitHub Actions**: GitHub Actions is GitHub's continuous integration/continuous deployment platform.
* **Docker**: Docker is the container runtime for running containers.
* **Docker Hub**: Docker Hub is the container registry service that hosts images.
* **Git**: Git is the version control system used to version this project.

### Diagram

```mermaid
flowchart LR
  A["Tagged Commit<br><small><code>v1.0.0</code></small>"]

  subgraph Actions["GitHub Actions"]
    direction LR
    B["Tag Push<br><small>Matching <code>v*</code></small>"]
    C["Check out repository to runner"]
    D["Tag Metadata Extractor<br><small><code>v1.0.0 -> 1, 1.0, latest</code>"]
    E["Login to Docker Hub<br><small>with <code>DOCKER_USERNAME</code> and <code>DOCKER_TOKEN</code></small>"]
    F["Setup build environment and platform emulator<br><small>QEMU and <code>docker buildx</code></small>"]
    G["Build and push to Docker Hub<br><small><code>platforms: linux/amd64, linux/arm64</code></small>"]
    B --> C --> D --> E --> F --> G
  end

  H["Docker Hub<br><code>:1, :1.0, :latest"]

  A --> B
  G --> H
```

### Citations

* [Flowcharts Syntax | Mermaid](https://mermaid.js.org/syntax/flowchart.html)
  - Mermaid documentation was used for understanding the basics of Mermaid.

* `show me an example of line breaks and code blocks in mermaid. do not render just give codeblock` using Claude Opus 5.5.
  - Claude was used for understanding how to add line breaks, code blocks, and it showed how to make text smaller using HTML syntax in a flowchart.

* [Mermaid Live Editor — Free](https://www.mermaideditor.io/)
  - This online Mermaid editor was used for getting examples of flowcharts templates with Mermaid code, before transitioning to using the Visual Studio Code Mermaid extension.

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

* Website appearing in browser window on `localhost` port `80` (no port shown in screenshot due to `80` being automatically truncated by Chrome): ![Website appearing in browser from localhost](images/ci/localhost_running.png)

* Docker process running: ![docker ps](images/ci/docker_ps.png)

### Citations

* `docker build image in current dir` using Google AI Mode.
  - Used this as a reference on the command syntax for building a Docker image in the current working directory.

* `docker push image` using Google AI Mode.
  - Used this as a reference on the command syntax for pushing an image to Docker Hub.

* `docker port mapping cli` using Google AI Mode.
  - Used this as a reminder on the direction ports are bound, which is `host:container`.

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

I tested that the workflow deployed upon push by pushing commits and watching the build status on the commits page in GitHub, as well as on the Actions page in GitHub. The GitHub Actions page shows that the status and the commit hash that caused the workflow to run.

GitHub Actions page: ![actions page](images/ci/actions_page.png)

I also verified that the workflow was actually pushing the image to Docker Hub by watching the pushed time on the Docker Hub repository's webpage. Also, upon the first successful workflow running, I observed that it created the new tag that I specified in the workflow, `latest`, which was not previously there. Additionally, `linux/amd64` and `linux/arm64` CPU architectures were displayed for that tag.

I then pulled the image from Docker Hub by running `docker pull jlpatel/project6:latest` and ran that container bound to port 80 by running `docker run -d -p 80:80 --name test jlpatel/project6:latest`. I navigated to `localhost:80` on my operating system and noticed it only displayed the message `It works!`, which signaled to me that something was wrong with the `Dockerfile`. I opened the `Dockerfile` and noticed there was a backtick in the path, so I tried `` localhost:80/` `` which correctly displayed the page. I removed the backtick from the `Dockerfile` and pushed the commit. I deleted the container, pulled the image again, and navigated to `localhost:80`, which correctly displayed the website.

In order to show a change of text, I left the current container `test` running. In facts.html, I updated the tagline from `A little trivia from each stop.` to `Some fun little trivia from each stop.`. I pushed this change to GitHub and waited for the workflow to finish running. Once it finished running, I pulled the same image by running `docker pull jlpatel/project6:latest` again and created a new container bound to port 81. I navigated to `localhost:81/facts.html` in my browser and observed that the change was applied. I also used `curl` and `diff` to show a diff between the same file running on port 80 and 81.

[Docker Hub Repository](https://hub.docker.com/r/jlpatel/project6)

### Proof

* Repository secrets page shows `DOCKER_USERNAME` and `DOCKER_TOKEN`: ![repo secrets](images/ci/secrets.png)

* Repository environment variable shows `DOCKER_HUB_REPO` existing: ![env variable](images/ci/environment_variable.png)

* GitHub Action build succeeding on commit `37d5a60b4f5c97bc4c0ed40d417cab20f06fd437`: ![GH Action build](images/ci/action_build_success.png)

* GitHub Action not running on `test-branch` branch since the checks image and `0/1` are not being displayed on the most recent commit: ![no check on commit](images/ci/commits_on_test-branch.png)

* Website before text change running on port `80`: ![before text change](images/ci/before_change_container.png)

* Website after text change running on port `81`: ![after text change](images/ci/after_change_container.png)

* Diff between port 80 (original) and 81 (updated text): ![text change diff](images/ci/website_diff.png)

### Citations

* [Quickstart for GitHub Actions](https://docs.github.com/en/actions/get-started/quickstart)
  - GitHub Actions official quickstart web page for learning the basics of the GitHub Actions YAML configuration.

* [Manage tags and labels with GitHub Actions](https://docs.docker.com/build/ci/github-actions/manage-tags-labels/)
  - Documentation on using extracting tags from a git commit's tag. This page wasn't as useful as the README for `docker/metadata-action@v6`, though.

* `docker buildx and login to docker hub` using Google AI Mode.
  - Syntax for using Docker Buildx and logging into Docker Hub. I used Gemini's GitHub Actions YAML formatting to make some adjustments compared to the sample workflows given by the instructor.

* [Sample Docker Workflow v2](https://github.com/pattonsgirl/CEG3120/blob/main/Projects/Project6/sample-workflows/docker-workflow-v2.yml)
  - I mainly used this workflow as the basis for the workflow in this repository. I added QEMU and make some formatting adjustments based on convention that I found online while researching.

* [Publishing Docker images](https://docs.github.com/en/actions/tutorials/publish-packages/publish-docker-images)
  - Documentation from GitHub on using GitHub Actions to publish to Docker Hub. I used this as a source to compare against the sample workflow above.

* `can i use a symlink in git` using Google AI Mode.
  - I used this to create a symbolic link so I can view the README when opening the repository on GitHub without having to navigate to `README-CI.md`

* https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-variables#using-the-vars-context-to-access-configuration-variable-values
  - Used to troubleshoot issue where `env` needed to actually be `vars` for the repository environment variable.

* `github docker push action warning about unexpected input dockerfile` using Google AI Mode.
  - I used this page to fix an issue where I used `dockerfile` rather than `file` in the workflow. `dockerfile` was used in version 1 of `docker/build-push-action` but changed in versions 2+.

* https://askubuntu.com/questions/229447/how-do-i-diff-the-output-of-two-commands
  - I used this page to learn how to use `diff` with a command's output as inputs to `diff` to show additional proof that the new Docker image changed text successfully on the website.

* https://stackoverflow.com/questions/7373752/how-do-i-get-curl-to-not-show-the-progress-bar
  - I used this page to fix an issue where `diff` was also showing `curl`'s progress bar. I ended using the `-s` (silent) flag to suppress this behavior.

## Part 3

### Tags

To see all tags in a repository, run `git tag -l`.

To generate a tag in a repository, decide whether to use a lightweight tag or an annotated tag. A lightweight tag is simply a pointer to a commit hash, and does not contain extra metadata. Conversely, an annotated tag includes metadata like name, email, date, description, and can also be cryptographically signed. Lightweight tags are typically used for temporary bookmarking a commit within a local repository, and annotated tags are typically used for software releases due to containing metadata.

To generate a lightweight tag, run `git tag <tag name>`. To generate an annotated tag, run `git tag -a <tag name> -m <description>`. To create version 1.0.0, I ran `git tag -a v1.0.0 -m "Version 1.0.0"`.

To push a tag to GitHub, run `git push origin <tag name>`. I ran `git push origin v1.0.0` to push the annotated tag I made earlier.

### GitHub Actions

The workflow triggers on push when a commit contains a tag starting with `v`. Example:
```yaml
on:
  push:
    tags:
      - "v*"
```

The workflow steps are similar to the steps in Part 2.

1. The first difference is the addition of a second step named `Extract git tag metadata for Docker tags`. This uses the `docker/metadata-action@v6` action which extracts metadata from `git` commits.
    - `id`: This field gives this step a name, so the step's output can later be reused. The name is `meta` in this workflow.
    - `with.images`: The `images` field is the image that will be tagged, which I moved from the final build action to here.
    - `with.tags`: The `tags` field is a list of tags that will be generated based on a specific syntax. `type=semver` extracts a valid `semver` git tag. `type=semver,pattern={{major}}` extracts the `major` component of a `semver` tag, which is `1` if the `semver` tag is `v1.0.0`. `type=semver,pattern={{major}}.{{minor}}` extracts the `major.minor` component of a `semver` tag, which is `1.0` if the `semver` tag is `v1.0.0`. The `latest` tag is automatically added.

2. The second difference is that in the last step to build and push to Docker Hub, the `with.tags` field's value has been changed to `${{ steps.meta.outputs.tags }}`, which references the generated tags in step 2 based on the `meta` ID name.

If this workflow were to be used in a different repository, the `DOCKER_USERNAME` and `DOCKER_TOKEN` secret variables will need to be updated, as well as the `DOCKER_HUB_REPO` environment variable. The repository will also need to tag their commits with the semantic versioning scheme so that tagged commits are automatically built and pushed to Docker Hub.

[GitHub Actions Workflow](https://github.com/WSU-kduncan/ceg3120-cicd-patel1734-f26/blob/main/.github/workflows/deploy-docker-image.yaml)

### Testing & Validation

I tested that the workflow only built and pushed when a valid `semver` tag was pushed by pushing an untagged commit and observing that no GitHub workflow was invoked. I verified that the image in Docker Hub works by running `docker pull jlpatel/project6:latest` to pull the image, running `docker run -d -p 80:80 --name test jlpatel/project6:latest` to run the container, and opening `localhost:80` in my browser to observe that the site was live.

[GitHub Repository Tagged Commit](https://github.com/WSU-kduncan/ceg3120-cicd-patel1734-f26/commit/212e28ca3a407d9939ce547ff6c5bc4c4c8bf2cb)

### Proof

* List git tags: ![git tag](images/ci/git_tag.png)

* Version 1.0.0 successfully released to Docker Hub: ![version 1.0.0 released to Docker Hub](images/ci/docker_hub_1.0_release.png)

* Untagged commit (`212e28ca3a407d9939ce547ff6c5bc4c4c8bf2cb`) not triggering workflow from commits view: ![untagged release commits](images/ci/untagged_release_not_triggering.png)

* Untagged commit (`212e28ca3a407d9939ce547ff6c5bc4c4c8bf2cb`) not triggering workflow from actions view: ![untagged release actions](images/ci/github_action_workflow_untagged_release_not_triggering.png)

* Docker digests are the same for `1.1`, `1`, and `latest`, but `1.0` is the older image: ![digest comparison](images/ci/docker_digests.png)

* Container version 1.0 with original text on port 80: ![original text](images/ci/browser_1.0.png)

* Container version 1.1 with modified text on port 81: ![modified text](images/ci/browser_1.1.png)

* Container version 1.0 and 1.1 diff: ![diff](images/ci/docker_diff_1.0_1.1.png)

* Docker Hub push times: ![push times](images/ci/docker_hub_releases.png)

### Citations

* https://github.com/docker/metadata-action
  - I referenced this for the syntax to create a versioned tag and have Docker build with this tag.

* `push tag to github` using Google AI Mode.
  - I referenced this for understanding how to push a tag to GitHub, or any remote.

* `annotated vs lightweight tags git` using Google AI Mode.
  - This explanation showed the differences between annotated and lightweight tags in `git`.