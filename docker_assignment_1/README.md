DOCKER ASSIGNMENT 1: DEVOPS UTILITY & PERMISSIONS REPORT
=======================================================

PROJECT OBJECTIVE
-----------------
The goal of this project was to demonstrate proficiency in Docker containerization, 
automated shell scripting, and Linux system administration. 

Part 1 focused on creating a time-aware web utility that dynamically changes 
content based on specific intervals using Nginx. 

Part 2 focused on security and multi-user environments, ensuring strict 
Read/Write/Execute (RWX) permissions within a shared directory structure.

PROJECT STRUCTURE
-----------------
The project is organized into two distinct modules to ensure isolation and 
maintainability.
```
.
├── part1/                # Web Utility Module
│   ├── Dockerfile        # Nginx configuration 
│   └── monitor.sh        # Time-logic background script
└── part2/                # Security & Permissions 
    ├── Dockerfile        # Ubuntu-based user 
    └── setup_ninjas.sh   

```

![project-tree](screenshots/project-structure.png)

-------------------------------------------------------

PART 1: DYNAMIC WEB UTILITY
---------------------------

INVENTORY CONFIGURATION
* Base Image: nginx:alpine (Minimal footprint)
* Domain: deepak.eklavya.com
* Active Intervals: 10:00-12:00 and 16:00-18:00
* Logic: Shell script loop overwriting index.html

STEP 1: RE-ROUTING THE DOMAIN
COMMAND
$ sudo nano /etc/hosts
(Added: 127.0.0.1 deepak.eklavya.com)

HOW WE ACHIEVED IT
We modified the host's DNS resolution file to intercept requests for the 
team domain, redirecting them to the Docker bridge interface.

![domain-mapping](screenshots/p1-step1.png)

STEP 2: IMPLEMENTING TIME LOGIC
COMMAND
$ nano monitor.sh
(Used 'date +%H' variable in an infinite while loop)

HOW WE ACHIEVED IT
A background script checks the system clock every 60 seconds. If the hour 
matches the assignment parameters, it uses the '>' operator to inject the 
correct greeting into the Nginx document root.

![script-logic](screenshots/p1-step2.png)

STEP 3: MULTI-PROCESS DOCKERFILE
COMMAND
$ nano Dockerfile
(CMD: monitor.sh & nginx -g "daemon off;")

HOW WE ACHIEVED IT
Since Docker containers traditionally run one process, we used the '&' 
operator to fork the monitor script into the background, allowing the 
Nginx web server to remain as the primary foreground process.

![dockerfile-p1](screenshots/p1-step3.png)

STEP 4: VERIFICATION VIA CURL
COMMAND
$ curl deepak.eklavya.com

OUTPUT
10-12 | Hello from Deepak

![p1-output](screenshots/p1-step4.png)

-------------------------------------------------------

PART 2: USER PRIVILEGE ISOLATION
--------------------------------

INVENTORY CONFIGURATION
* Base Image: ubuntu:24.04
* Users: Mohan, Uma, Shikha, Mayank
* Primary Group: Ninjas
* Directory: /Data/Ninjas/

STEP 1: AUTOMATED USER PROVISIONING
COMMAND
$ nano setup_ninjas.sh
(Executed groupadd and useradd commands)

HOW WE ACHIEVED IT
We created a loop that automates the creation of all four users and 
simultaneously assigns them to the 'Ninjas' group to allow for shared 
read-access later.

![user-creation](screenshots/p2-step1.png)

STEP 2: DIRECTORY ARCHITECTURE
COMMAND
$ mkdir -p /Data/Ninjas/{Mohan,Uma,Shikha,Mayank}

HOW WE ACHIEVED IT
We built a nested hierarchy inside the root directory to simulate a real-world 
shared production environment.


STEP 3: APPLYING LEAST PRIVILEGE PRINCIPLE
COMMAND
$chown Mohan:Ninjas /Data/Ninjas/Mohan$ chmod 750 /Data/Ninjas/Mohan

HOW WE ACHIEVED IT
We used 'chown' to make Mohan the owner of his specific folder. We set 
the permission bits to 750 (rwxr-x---), which allows the owner full 
control (7), the group read/entry access (5), and others zero access (0).



STEP 4: SECURITY TESTING
COMMAND
$docker exec -u Mohan -it ninja-assignment bash$ touch /Data/Ninjas/Uma/test.txt

OUTPUT
touch: cannot touch '/Data/Ninjas/Uma/test.txt': Permission denied

HOW WE ACHIEVED IT
By executing the container as user 'Mohan', we proved that the Linux 
Kernel enforces the permissions, preventing unauthorized writes to 
other users' directories while allowing Mohan to work in his own.

![security-proof](screenshots/p2-step4.png)
