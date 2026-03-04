DOCKER ASSIGNMENT REPORT
========================

PART 1: SPRING 3 HIBERNATE APPLICATION
--------------------------------------

INVENTORY CONFIGURATION
-----------------------
* Host OS: Ubuntu
* Base Images: maven:3.6-jdk-8-slim, tomcat:9-jdk8-openjdk-slim
* Database: MySQL 5.7
* Application Framework: Spring 3, Hibernate
* Network: s3-network (Bridge)
* Host Port Mapping: 8081:8080 (due to Jenkins port conflict)

COMMANDS
--------
## 1. Create Docker Network
```
docker network create s3-network
```

![deployment-status](screenshots/deployment1-status.png)

## 2. Start MySQL Container
```
docker run -d --name mysql-db \
  --network s3-network \
  -e MYSQL_ROOT_PASSWORD=password \
  -e MYSQL_DATABASE=employeedb \
  mysql:5.7
```


## 3. Update Configuration
```
 Edit src/main/resources/database.properties
 database.url=jdbc:mysql://mysql-db:3306/employeedb
```
## 4. Build Application Image
```
docker build -t s3-hibernate-app .
```
## 5. Run Application Container
```docker run -d --name s3-app \
  --network s3-network \
  -p 8081:8080 \
  s3-hibernate-app
```
OUTPUT
------
Successfully built s3-hibernate-app
Successfully tagged s3-hibernate-app:latest
Container s3-app started on port 8081

![deployment-status](screenshots/deployment-status.png)

NETWORK VALIDATION (PING)
-------------------------
COMMAND
-------
```
docker exec -it s3-app ping mysql-db
```
OUTPUT
------
PING mysql-db (172.20.0.2) 56(84) bytes of data.
64 bytes from mysql-db.s3-network (172.20.0.2): icmp_seq=1 ttl=64 time=0.085 ms
64 bytes from mysql-db.s3-network (172.20.0.2): icmp_seq=2 ttl=64 time=0.054 ms

![ping-test](screenshots/ping-test.png)

DATABASE CONNECTIVITY VALIDATION
--------------------------------
COMMAND
-------
docker logs s3-app

OUTPUT
------
INFO: Deploying web application archive [/usr/local/tomcat/webapps/ROOT.war]
Hibernate: create table employee (id bigint not null auto_now, ...)
INFO: SessionFactory created successfully
INFO: Server startup in [12543] milliseconds

![logs-validation](screenshots/logs-validation.png)

WEB UI ACCESSIBILITY
--------------------
COMMAND
-------
Access browser at http://localhost:8081

OUTPUT
------
HTML Page rendered with Employee Management System interface.

![web-ui](screenshots/web-ui.png)

# ASSIGNMENT PART-2 : OT-MICROSERVICES DEPLOYMENT



## PROJECT ARCHITECTURE
-----------------------

The OT-Microservices application is deployed using a multi-tier containerized architecture. All components communicate over a private Docker bridge network (`ot-network`), with Nginx serving as the single entry point for external traffic.



ARCHITECTURE COMPONENTS
-----------------------

1. EXTERNAL LAYER (Port 80)
   - Nginx Reverse Proxy: Receives all incoming traffic and routes it to internal services based on URL paths.

2. PRESENTATION LAYER
   - React Frontend: A Node.js application (served via 'serve') providing the user dashboard.

3. SERVICE LAYER (Go)
   - Attendance Service: Handles employee clock-in/out logic.
   - Employee Service: Manages employee profiles and metadata.
   - Salary Service: Processes payroll and compensation data.

4. DATA LAYER
   - MySQL: Relational database providing persistence for Attendance records.
   - Elasticsearch: Document-based search engine for Employee and Salary records.

TRAFFIC FLOW LOGIC
------------------
```
User Request -> Nginx (Port 80)
   |
   |-- /           --> empms-frontend:5000
   |-- /attendance --> attendance-app:8081
   |-- /employee   --> employee-app:8083
   |-- /salary     --> salary-app:8082

   ```


INVENTORY CONFIGURATION
-----------------------
* Database Layer: MySQL (Attendance), Elasticsearch (Employee/Salary)
* Backend Layer: Go-based Microservices (Attendance, Employee, Salary)
* Frontend Layer: React.js application (served via Node.js/Serve)
* Proxy Layer: Nginx Proxy 
* Network: ot-network (Docker Bridge)

STEP 1: DATABASE INITIALIZATION
-------------------------------
COMMAND:
$docker run -d --name empms-db --network ot-network mysql:5.7$ docker run -d --name empms-es --network ot-network elasticsearch:7.17.0

OUTPUT:
Database containers successfully started and listening on internal ports 3306 and 9200.
![step1-databases](screenshots/step1-db-running.png)

STEP 2: BACKEND MICROSERVICES DEPLOYMENT
----------------------------------------
COMMAND:
```
cd attendance && docker build -t attendance-service . 
docker run -d --name attendance-app --network ot-network attendance-service
```
```
cd ../employee && docker build -t employee-service .
docker run -d --name employee-app --network ot-network employee-service
```
```
cd ../salary && docker build -t salary-service . 
docker run -d --name salary-app --network ot-network salary-service
```
OUTPUT:
All three Go services are healthy and connected to their respective databases.
![step2-backends](screenshots/step2-backends-running.png)

STEP 3: FRONTEND CONTAINERIZATION
---------------------------------
COMMAND:
# Updated Dockerfile to use node:16-bullseye-slim
```
cd frontend && docker build -t empms-frontend .$ docker run -d --name empms-frontend --network ot-network empms-frontend
```
OUTPUT:
React frontend built and serving production files on container port 5000.
![step3-frontend](screenshots/step3-frontend-build.png)

STEP 4: NGINX (Reverse) PROXY SETUP
---------------------------------
COMMAND:
# Modified nginx.conf to route traffic directly to app containers
```
cd webserver && docker build -t empms-webserver .$ sudo systemctl stop nginx # Stop host Nginx to free port 80
```
``` docker run -d --name empms-webserver --network ot-network -p 80:80 empms-webserver
```
OUTPUT:
Nginx successfully proxying Port 80 traffic to frontend and backend services.
![step4-nginx-config](screenshots/step4-nginx-config.png)

STEP 5: FINAL VALIDATION
------------------------
COMMAND:

```
$curl http://localhost/attendance/healthz
```
OUTPUT:
Status 200 OK. JSON Response: {"database":"MySQL","message":"MySQL is running","status":"up"}.
All 7 containers verified in 'Up' status.
![step5-validation](screenshots/step5-final-check.png)