# CD

## Part 1

### EC2 Instance Details

The AMI is `ami-0fb57162f2ee56a59`, which is Ubuntu 26.04 LTS (HVM) running on ARM64.

The recommended volume size stated in the instructions is 30GB, so I made the instance with 30GB.

The Security Group configuration is as follows:

#### Inbound

| IP version | Type | Protocol | Port range | Source |
| ---------- | ---- | -------- | ---------- | ------ |
| IPv4 | Custom TCP | TCP | 9000 | 9.234.98.160/28   |
| IPv4 | Custom TCP | TCP | 9000 | 185.199.108.0/22  |
| IPv4 | Custom TCP | TCP | 9000 | 9.234.106.48/28   |
| IPv4 | Custom TCP | TCP | 9000 | 72.58.227.15/32   |
| IPv4 | Custom TCP | TCP | 9000 | 192.30.252.0/22   |
| IPv4 | SSH        | TCP | 22   | 130.108.0.0/16    |
| IPv4 | SSH        | TCP | 22   | 72.58.227.15/32   |
| IPv4 | Custom TCP | TCP | 9000 | 140.82.112.0/20   |
| IPv4 | HTTP       | TCP | 80   | 0.0.0.0/0         |
| IPv4 | Custom TCP | TCP | 9000 | 9.234.98.176/28   |
| IPv6 | Custom TCP | TCP | 9000 | 2a0a:a440::/29    |
| IPv4 | Custom TCP | TCP | 9000 | 143.55.64.0/20    |
| IPv6 | Custom TCP | TCP | 9000 | 2606:50c0::/32    |

This allows for inbound SSH traffic from my home network, `72.58.227.15/32`, as well as from Wright State's network, `130.108.0.0/16`.

This allows all inbound HTTP traffic on port 80 from the internet, so that anyone can access the website being hosted from the Docker instance.

The rest of the rules with port 9000 are GitHub's webhook IP addresses, and my home network's IP address for testing purposes.

This configuration is based on allowing only the bare minimum number of clients to access the instances on this Security Group, which is paramount for security.

#### Outbound

| IP version | Type | Protocol | Port range | Source |
| ---------- | ---- | -------- | ---------- | ------ |
| IPv4 | All traffic | All | All | 0.0.0.0/0         |

This allows all outbound IPv4 traffic from the Security Group and therefore the Ubuntu instance, which allows the instance to reach out to the internet without restrictions, which is helpful for troubleshooting purposes. The instructions do not state to change the outbound Security Group rules, so I did not do so.

### Docker Setup

#### Installation

To install Docker on an EC2 instance (or any APT-based instance), follow the instructions below:

1. Update the APT package repository on the local machine by running `sudo apt update`.

2. Install trusted TLS certificates and `curl` onto the machine by running `sudo apt install ca-certificates curl`.

3. Create a directory to store third party keyrings, which is later used by Docker by running `sudo install -m 0755 -d /etc/apt/keyrings`.

4. Download Docker's GPG key and import it to the newly created key rings directory: `sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc`.

5. Allow any user on the system to read Docker's GPG key by running `sudo chmod a+r /etc/apt/keyrings/docker.asc`.

6. Add Docker's repository to the APT source list by running:
```bash
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
```

7. Update the APT source repository, which now includes the newly added Docker APT repository by running `sudo apt update`.

8. Install Docker engine, alongside its dependencies by running `sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin`.

9. If you wish to run Docker without needing `sudo` permissions, add your current user to the `docker` group by running `sudo usermod -aG docker $USER`.

#### Verification

To verify that Docker is running, follow the instructions below:

1. Ensure that its currently running as a systemd service by running `sudo systemctl status docker`. Make sure it says `Active: active (running)`, and if you wish for Docker to automatically start when the instance starts, make sure it says `enabled` in the `Loaded:` section.

2. Run `docker --version` to ensure `docker` is in your PATH.

3. Run `docker run hello-world`, which will print out `Hello from Docker!` if Docker is successfully able to pull images and run containers. This container will automatically exit once it prints.

### Testing on EC2 Instance

To pull a container image from the Docker Hub repository, run `docker pull <image name>`. In this instance, I ran `docker pull jlpatel/project6:latest` to download the latest version of the `project6` repository from my Docker Hub account.

To run a container from an image, run `docker run <image name>`. By default, this will pull the specified image, run it, and attach your terminal to the container's output.

In the testing phase, it can be helpful to attach your terminal to the container and send commands to the container. By default, `docker run` will only allow you to see the output of the container, and typing in commands will not send it to the container. Using `docker run -it <image name>` allows you to attach your terminal to the container to send commands.

In production, the intended behavior typically is for a container to run itself in the background. To run a container in the background, use `docker run -d`, which runs the container in detached mode. 

If you would like to expose ports from the container to the use, use the `-p` flag in `host:container` port format. If your container exposes port 80 in its Dockerfile and you want to access that on your host at port 80 as well, use `-p 80:80`. If you want to access port 80 on your container from port 8080 on your host, then use `-p 8080:80`.

Sometimes a system can lose power. When that power comes back on, it can be desirable for a container to automatically start running. Using the `--restart always` or `--restart unless-stopped` flags will make your container start up when the operating system starts up. `--restart always` will always restart the container, whereas `--restart unless-stopped` will restart the container if the container was not stopped already. `--restart unless-stopped` is the most common choice in production to avoid the container being constantly restarted if there is an issue causing the container to exit on its own.

It can also be helpful to specify a human-readable name for a container. Using `--name <name>` makes it easier to reference the container in the command line. If this option is not used, then Docker will automatically give each container its own name.

To run my website in production, the command I'm using is `docker run -d --restart unless-stopped -p 80:80 --name website jlpatel/project6:latest`, which has a restart policy of `unless-stopped`, binds port 80 on the container to port 80 on the host, names the container `website`, and uses the `jlpatel/project6:latest` image.

To verify that the container is successfully serving the web application, attempt to connect to it with `curl` on the host port you bound the container to earlier with the `-p` flag. I chose to bind port 80 on the host to port 80 on the container for my website, so running `curl localhost:80` successfully shows my website.

### Scripting Container Refresh

To deploy a container, I created a bash script. At the top of the bash script, there are two variables `CONTAINER_NAME` and `DOCKER_HUB_IMAGE`.

* `CONTAINER_NAME`
  - The name of the container that the script references, which is used for stopping, removing, and starting a new container.

* `DOCKER_HUB_IMAGE`
  - The name of the Docker Hub image that is pulled and used for the container.

I created those two variables instead of hardcoding them in the command because it's easier to make changes to the script without manually updating hardcoding values.

* `docker stop $CONTAINER_NAME 2>/dev/null && docker rm $CONTAINER_NAME || true`
  - First, this command runs `docker stop` which gracefully shuts down the container. If a container with `$CONTAINER_NAME` does not exist, Docker will throw an error by default. This command redirects that error message on `stderr` (which is `2>`) to `/dev/null`, which is a device file that discards all data written to it. This prevents the script showing an error message if the container does not already exist. If `docker stop` was successful, the container with `$CONTAINER_NAME` already exists, so it will attempt to remove the container with `docker rm`. `docker stop` simply stops the container, so the container must be removed before a new container with the same name can be created. `|| true` at the very end pipes the output of both commands to `true`, which is a command that always returns an exit code of `1`. This is a successful exit code, preventing the script from reporting an error if the container did not exist already.

* `docker pull $DOCKER_HUB_IMAGE`
  - Pulls the image based on the name in `DOCKER_HUB_IMAGE`.

* `docker run -d --restart unless-stopped -p 80:80 --name $CONTAINER_NAME $DOCKER_HUB_IMAGE`
  - Runs in detached mode, so the container is in the background.
  - Restarts the container unless the container itself is stopped or exits on its own.
  - Binds port 80 on the host to port 80 on the container.
  - Names the container after the value in `CONTAINER_NAME`.
  - Uses the image defined in `DOCKER_HUB_IMAGE` as the image for the container.

To verify that the script stops, removes, pulls, and runs a new container, run the script and then use `docker ps` to verify that a new container was created. If a container was already running, `docker ps` will report when the container was created in the `CREATED` field. Reference that field and compare it to when you ran to script to determine if the container was removed and recreated.

[Deployment Script](deployment/deployment.sh)

### Proof

* This is my EC2 instance actively running: ![ec2 running](images/cd/instance.png)

* These are the inbound rules for the Security Group that my EC2 instance is using: ![SG rules](images/cd/security_group_rules.png)

* Docker is running and reporting its version, as well as current processes, without `sudo`: ![docker non-root](images/cd/docker_instance.png)

* Docker is running the image and mapping port 80 on the host to port 80 on the container: ![running](images/cd/docker_port_mapping.png)

* The website is being served from the EC2 instance's Elastic IP address: ![public internet running](images/cd/website_running_from_image.png)

* `docker ps` after the [deployment.sh](deployment/deployment.sh) script was ran showing it created a new container. It also shows the restart policy, and that the EC2 instance has not been restarted yet: ![deployment before restart](images/cd/deployment_instance_before_restart.png)

* `docker ps` and `uptime` confirming that the Docker container was created automatically upon restart: ![deployment after restart](images/cd/deployment_instance_after_restart.png)

### Citations

* [Install Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/)
  - Instructions for properly installing Docker on Ubuntu instances, which is the basis for the instruction manual above.

* `use docker without sudo` using Google AI Mode.
  - Used for getting the `sudo usermod -aG docker $USER` command to add the current `ubuntu` user (`$USER`) to the `docker` group.

* [Bash scripting cheatsheet](https://devhints.io/bash)
  - Used as a reference for bash.

* `convert this to a markdown table with IP version, type, protocol, port range, and source fields`, `give me the syntax` using Claude Opus 5.5
  - I pasted a picture of the Security Groups table from AWS and had it create a Markdown table for me. While I am perfectly capable of manually typing out the Security Group configuration in the Markdown table format, this made it easier to focus on the rest of the assignment.

* `what's the difference between -it and no flags at all because it still attaches my terminal to it in docker` using Google AI Mode.
  - I asked Google AI Mode for the differences between running `docker run` with the `-it` flag, and without, because I observed that both commands bound my terminal to the container. `-it` allows me to interactively runs commands on the container, whereas without flags, I can only see the output of the container.

* `how to confirm docker can run containers` using Google AI Mode.
  - I used this to find the method of confirming Docker working with `docker run hello-world`.

## Part 2

