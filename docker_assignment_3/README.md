DOCKER WEB SERVER ASSIGNMENT
===========================

OVERVIEW
--------
This assignment demonstrates the creation of a custom Docker image using a 
Dockerfile to host a static web application on an Ubuntu-based container.

INVENTORY CONFIGURATION
-----------------------
- Base OS: Ubuntu (latest)
- Runtime: Node.js, npm
- Web Server: http-server (global npm package)
- Application Path: /usr/apps/hello-docker/
- Content: Customized index.html (Theme: Biking, Gym, DevOps)

![project-tree](screenshots/project-structure.png)

STEP 1: DOCKERFILE CREATION
---------------------------
COMMAND:
vi Dockerfile

(See content below)
FROM ubuntu:latest
MAINTAINER Deepak
RUN apt-get update
RUN apt-get install -y nodejs npm
RUN test -e /usr/bin/node || ln -s /usr/bin/nodejs /usr/bin/node
RUN npm install -g http-server
WORKDIR /usr/apps/hello-docker/
COPY index.html .
CMD ["http-server", "-s"]

OUTPUT:
Dockerfile created successfully.

![dockerfile-screenshot](screenshots/dockerfile-content.png)

STEP 2: BUILDING THE IMAGE
--------------------------
COMMAND:
docker build -t deepak:docker-web .

OUTPUT:
Step 1/9 : FROM ubuntu:latest
...
Step 5/9 : RUN test -e /usr/bin/node || ln -s /usr/bin/nodejs /usr/bin/node
...
Successfully built d9250eb8d9e9
Successfully tagged deepak:docker-web

![build-output](screenshots/docker-build.png)

STEP 3: RUNNING THE CONTAINER
-----------------------------
COMMAND:
docker run -d -p 8087:8080 --name deepak-container deepak:docker-web

OUTPUT:
c75b42002efca06d2b34933d... (Container ID)


STEP 4: ACCESSING THE WEBPAGE
-----------------------------
URL:
http://localhost:8087/index.html

OUTPUT:
Browser displays custom "Deepak | DevOps & Adrenaline" themed page.

![webpage-preview](screenshots/webpage-result.png)

STEP 5: CLEANUP
---------------
COMMAND:
docker stop deepak-container
docker rm deepak-container
docker rmi deepak:docker-web

OUTPUT:
deepak-container
deepak-container
Untagged: deepak:docker-web
Deleted: sha256:d9250eb8d9e9...

