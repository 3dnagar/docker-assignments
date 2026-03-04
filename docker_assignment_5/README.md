# OT-Microservices - Kubernetes Pod Assignment


## Objective

Deploy the OT-Microservices application on a local Kubernetes cluster (Kind)
by creating pods for each service, building custom Docker images from scratch,
and validating inter-service connectivity.

## Prerequisites

- Docker
- Kind (Kubernetes in Docker)
- kubectl
- Git

## Repository

Source Code: https://github.com/opstree/OT-Microservices-Training

## Cluster Setup

- Tool: Kind (Kubernetes in Docker)
- Cluster Name: kind (default)


## Setup

## Option 1: MySQL in one pod, Attendance in one pod


## MySQL Pod


DOCKERFILE
- Image: mariadb:10.6 (drop-in MySQL replacement, lower memory usage)
- Official image used, no custom Dockerfile needed

CONFIGURATION
- MYSQL_ROOT_PASSWORD: password
- MYSQL_DATABASE: attendancedb
- Resource Limits: 256Mi memory

COMMAND
-------
```
kubectl apply -f mysql-pod.yaml
kubectl apply -f mysql-service.yaml
```

OUTPUT
------

```
pod/mysql-pod created
service/mysql-service created
```
```
NAME        READY   STATUS    RESTARTS   AGE
mysql-pod   1/1     Running   0          6s
```
![mysql-pod-running](screenshots/mysql-pod-running.png)

Attendance Pod
--------------------------------------------------------------------



config.yaml
-----------

```
attendance:
  api_port: "8081"
mysql:
  enabled: true
  db_name: "attendancedb"
  host: "mysql-service:3306"
  username: root
  password: password
```

COMMAND
-------
```
docker build -t attendance:v1 .
kind load docker-image attendance:v1
kubectl apply -f attendance-pod.yaml
```
OUTPUT
------
```
NAME             READY   STATUS    RESTARTS   AGE
attendance-pod   1/1     Running   0          12s
mysql-pod        1/1     Running   0          36s
```

Validation - Attendance to MySQL Connectivity
--------------------------------------------------------------------

COMMAND
-------
```
kubectl exec attendance-pod -- curl -s http://localhost:8081/attendance/healthz
```

OUTPUT
------

```
{"database":"MySQL","message":"MySQL is running","status":"up"}
```

![attendance-healthz](screenshots/attendance-healthz.png)



STEP 2 - Elasticsearch, Salary and Employee Setup
====================================================================

--------------------------------------------------------------------
Elasticsearch Pod
--------------------------------------------------------------------

CONFIGURATION
- Image: elasticsearch:7.17.0
- discovery.type: single-node
- ES_JAVA_OPTS: -Xms128m -Xmx128m (memory limited for Kind)
- xpack.security.enabled: false
- Resource Limits: 512Mi memory


COMMAND
-------

```
docker pull elasticsearch:7.17.0
kind load docker-image elasticsearch:7.17.0
kubectl apply -f es-pod.yaml
kubectl apply -f es-service.yaml
```

OUTPUT
------

```
NAME     READY   STATUS    RESTARTS   AGE
es-pod   1/1     Running   0          9s
```

--------------------------------------------------------------------
Validation - Elasticsearch
--------------------------------------------------------------------

COMMAND
-------
```
kubectl exec es-pod -- curl -s http://localhost:9200
```
OUTPUT
------
```
{
  "name" : "es-pod",
  "cluster_name" : "docker-cluster",
  "version" : {
    "number" : "7.17.0"
  },
  "tagline" : "You Know, for Search"
}
```
![es-healthz](screenshots/es-healthz.png)

--------------------------------------------------------------------
Salary Pod
--------------------------------------------------------------------


COMMAND
-------
```
docker build -t salary:v1 .
kind load docker-image salary:v1
kubectl apply -f salary-pod.yaml
```

OUTPUT
------

```
NAME         READY   STATUS    RESTARTS   AGE
salary-pod   1/1     Running   0          7s
```

--------------------------------------------------------------------
Validation - Salary to ES Connectivity
--------------------------------------------------------------------

COMMAND
-------
```
kubectl exec salary-pod -- curl -s http://localhost:8082/salary/healthz
```
OUTPUT
------
{"database":"elasticsearch","message":"Elasticsearch is running","status":"up"}

![salary-healthz](screenshots/salary-healthz.png)


Employee Pod
--------------------------------------------------------------------


COMMAND
-------
```
docker build -t employee:v1 .
kind load docker-image employee:v1
kubectl apply -f employee-pod.yaml
```
OUTPUT
------

```
NAME           READY   STATUS    RESTARTS   AGE
employee-pod   1/1     Running   0          7s
```


Validation - Employee to ES Connectivity
--------------------------------------------------------------------

COMMAND
-------
```
kubectl exec employee-pod -- curl -s http://localhost:8083/employee/healthz
```
OUTPUT
------
{"database":"elasticsearch","message":"Elasticsearch is running","status":"up"}

![employee-healthz](screenshots/employee-healthz.png)



## STEP 3 - Frontend and Webserver Setup


###  Frontend Pod


COMMAND
-------
```
docker build -t frontend:v1 .
kind load docker-image frontend:v1
kubectl apply -f frontend-pod.yaml
```
OUTPUT
------

```
NAME           READY   STATUS    RESTARTS   AGE
frontend-pod   1/1     Running   0          6s
```




Validation - Frontend
--------------------------------------------------------------------

COMMAND
-------

```
kubectl exec webserver-pod -- curl -s -o /dev/null -w "%{http_code}" http://frontend-service:5000
```
OUTPUT
------
200

![frontend-healthz](screenshots/frontend-healthz.png)

Webserver Pod
--------------------------------------------------------------------


COMMAND
-------

```
docker build -t webserver:v1 .
kind load docker-image webserver:v1
kubectl apply -f webserver-pod.yaml
kubectl apply -f webserver-service.yaml
```

OUTPUT
------
```
NAME            READY   STATUS    RESTARTS   AGE
webserver-pod   1/1     Running   0          6s
```


Validation - Webserver
--------------------------------------------------------------------

COMMAND
-------

```
kubectl exec webserver-pod -- curl -s http://localhost:80/healthz
kubectl port-forward service/webserver-service 8081:80
```
OUTPUT
------
HTTP 200 OK
Forwarding from 127.0.0.1:8081 -> 80

Browser: http://localhost:8081

![webserver-browser](screenshots/webserver-browser.png)


Final State - All Pods and Services
====================================================================

COMMAND
-------

```
kubectl get pods
kubectl get services
```
OUTPUT - PODS
-------------
```
NAME             READY   STATUS    RESTARTS   AGE
attendance-pod   1/1     Running   0          23m
employee-pod     1/1     Running   0          12m
es-pod           1/1     Running   0          14m
frontend-pod     1/1     Running   0          6m
mysql-pod        1/1     Running   0          23m
salary-pod       1/1     Running   0          12m
webserver-pod    1/1     Running   0          6m
```
OUTPUT - SERVICES
-----------------
```
NAME                 TYPE        CLUSTER-IP      PORT(S)        AGE
attendance-service   ClusterIP   10.96.168.213   8081/TCP       6m
employee-service     ClusterIP   10.96.123.197   8083/TCP       6m
es-service           ClusterIP   10.96.171.72    9200/TCP       14m
frontend-service     ClusterIP   10.96.160.197   5000/TCP       6m
kubernetes           ClusterIP   10.96.0.1       443/TCP        6h46m
mysql-service        ClusterIP   10.96.145.42    3306/TCP       27m
salary-service       ClusterIP   10.96.9.179     8082/TCP       6m
webserver-service    NodePort    10.96.87.0      80:30080/TCP   6m
```
![final-state](screenshots/final-state.png)



Key Learnings
====================================================================

1. Multi-stage Docker builds reduce image size drastically
   Example: frontend went from 1.48GB to 146MB

2. Never use latest tag in Dockerfiles - use specific versions
   latest changes overnight and breaks builds

3. Kubernetes Services provide stable DNS names for pods
   Pod IPs are dynamic - Service names are permanent

4. Services are only needed when a pod needs to be reached by others
   mysql-service needed immediately - salary-service needed only in Step 3

5. Kind requires images to be loaded explicitly
   kind load docker-image <image-name>

6. imagePullPolicy: Never must be set for locally loaded images in Kind
   Without it K8s tries to pull from internet and fails

7. OOMKilled pods need resource limits and lighter images
   mysql:5.7 OOMKilled - fixed by switching to mariadb:10.6 with args

8. ERR_OSSL_EVP_UNSUPPORTED fixed using NODE_OPTIONS=--openssl-legacy-provider
   Caused by webpack v4 using MD4 hash removed from OpenSSL 3 in Node 18

9. Docker-compose service names must be replaced with K8s service names
   empms-db -> mysql-service
   empms-es -> es-service
   empms-frontend -> frontend-service


Author
====================================================================
Name    : Deepak
Cluster : Kind (local)
Date    : February 2026
