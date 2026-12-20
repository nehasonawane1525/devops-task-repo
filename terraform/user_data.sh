# Update the installed packages on instance.
yum update -y

# Install Docker.
yum install -y docker

# Start the Docker service.
service docker start

# Enable the Docker service.
systemctl enable docker

# Add ec2-user to the Docker group.
usermod -a -G docker $USER

# Apply the group membership.
newgrp docker