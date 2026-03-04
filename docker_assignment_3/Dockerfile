FROM ubuntu:latest
MAINTAINER Deepak
RUN apt-get update
RUN apt-get install -y nodejs npm
RUN test -e /usr/bin/node || ln -s /usr/bin/nodejs /usr/bin/node
RUN npm install -g http-server
WORKDIR /usr/apps/hello-docker/
COPY index.html .
CMD ["http-server", "-s"]
