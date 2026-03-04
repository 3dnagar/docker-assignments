#!/bin/bash

# 1. Create a common group for all our Ninjas
groupadd Ninjas

# 2. Create the users and add them to the 'Ninjas' group
# -m creates a home directory for each user
for person in Mohan Uma Shikha Mayank; do
    useradd -m -g Ninjas $person
done

# 3. Create the required directory structure
mkdir -p /Data/Ninjas/Mohan /Data/Ninjas/Uma /Data/Ninjas/Shikha /Data/Ninjas/Mayank

# 4. Set Global Permissions
# Change ownership so the Ninjas group 'owns' the Data folder
chown -R root:Ninjas /Data

# Set default permissions: Owner=Full(7), Group=Read/Execute(5), Others=None(0)
chmod -R 750 /Data

# 5. Apply the "Mohan-Only-Write" Rule
# We give Mohan ownership of his specific folder
chown Mohan:Ninjas /Data/Ninjas/Mohan

# Now Mohan has 7 (Read/Write/Execute) but others in the group only have 5 (Read/Execute)
chmod 750 /Data/Ninjas/Mohan
