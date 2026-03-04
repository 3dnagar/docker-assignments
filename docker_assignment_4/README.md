#  Docker Microservices Deployment Report
------------------------------------------------------

## 1. PROJECT OVERVIEW
----------------------
This assignment involved the containerization of a multi-tier microservices architecture. The objective was to transform a local source-code-dependent setup into a portable, cloud-ready stack that is highly available and easily deployable by other team members like Gourav.

## 2. INVENTORY CONFIGURATION
-----------------------------
The environment is orchestrated using Docker Compose version 3.2, utilizing a private bridge network for secure inter-service communication.

* **Frontend**: React-based web interface (3dnagar/frontend:v1)
* **Backend Services**: 
    - Attendance Service (3dnagar/attendance:v1)
    - Salary Service (3dnagar/salary:v1)
    - Employee Service (3dnagar/employee:v1)
* **Database**: MySQL 5.7 for persistent relational data storage.
* **Search Engine**: Elasticsearch 7.17.6 for high-performance data indexing.
* **Reverse Proxy**: Traefik v2.9 for dynamic routing and load balancing.

![inventory-setup](screenshots/inventory-setup.png)

## 3. STEP 1: DOCKER HUB REGISTRY PUSH
--------------------------------------
To ensure the project is portable, local images were tagged and uploaded to a central registry. This separates the build environment from the deployment environment.

COMMAND:
```
docker tag ot-microservices-salary:v1 3dnagar/salary:v1
docker push 3dnagar/salary:v1
docker push 3dnagar/attendance:v1
docker push 3dnagar/employee:v1
docker push 3dnagar/frontend:v1
```
OUTPUT:
```
The push refers to repository [docker.io/3dnagar/salary]
v1: digest: sha256:66b55cdbdb... size: 1785
The push refers to repository [docker.io/3dnagar/attendance]
v1: digest: sha256:b040f56ac8... size: 2837
```
![docker-hub-push](screenshots/docker-hub-push1.png)
![docker-hub-push](screenshots/docker-hub-push.png)

## 4. STEP 2: REGISTRY-BASED DEPLOYMENT
---------------------------------------
The docker-compose.yaml was updated to pull images directly from the 3dnagar registry. All local source code and original images were removed to verify that the stack can run independently.

COMMAND:
```
docker-compose up -d
```
OUTPUT:
```
[+] Running 8/8
✔ Network ot-microservices Created
✔ Container empms-db Started
✔ Container empms-es Started
✔ empms-salary Pulled
✔ empms-attendance Pulled
✔ Container empms-traefik-1 Started
```
![registry-deployment](screenshots/registry-deployment.png)

## 5. STEP 3: HIGH AVAILABILITY & LOAD BALANCING
------------------------------------------------
High Availability (HA) was achieved by scaling the backend services. Traefik automatically detects these new instances and balances traffic across them using the round-robin algorithm.

COMMAND:
```
docker-compose up -d --scale empms-employee=2 --scale empms-salary=2 --scale empms-attendance=2
```
OUTPUT:
```
✔ Container empms-employee-1 Started
✔ Container empms-employee-2 Started
✔ Container empms-salary-1 Started
✔ Container empms-salary-2 Started
```
![scaling-ha](screenshots/scaling-ha.png)

## 6. STEP 4: TRAEFIK ROUTING VERIFICATION
------------------------------------------
Traefik manages all incoming traffic on port 80. It uses Docker labels to route requests to the correct service based on the URL path prefix.

COMMAND:

```
docker ps (to verify all containers and ports)
Access http://localhost:8090 (Traefik Dashboard)
```
![traefik-dashboard](screenshots/traefik-dashboard.png)

## 7. BONUS: SELECTIVE SERVICE EXECUTION
----------------------------------------
Demonstrated the ability to run specific components of the stack. Docker Compose automatically starts dependencies (like the Database) when a specific service is requested.

COMMAND:
```
docker-compose up -d empms-attendance
```
OUTPUT:
✔ Container empms-db Started
✔ Container empms-attendance Started

![selective-execution](screenshots/selective-execution.png)

## 8. CONCLUSION
----------------
The Eklavya microservices stack is now fully containerized and hosted in the 3dnagar registry. It supports automatic scaling, dynamic routing via Traefik, and is completely decoupled from the local development environment.
