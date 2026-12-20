# Update the installed packages on instance
sudo yum update -y

# Install Docker.
sudo yum install -y docker

# Start the Docker service.
sudo service docker start

# Enable the Docker service.
sudo systemctl enable docker

# Add ec2-user to the Docker group.
sudo usermod -a -G docker $USER

# Apply the group membership.
sudo newgrp docker

#starting  amazon-ssm-agent service
sudo systemctl restart amazon-ssm-agent
sudo systemctl enable amazon-ssm-agent
