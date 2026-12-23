#!/bin/bash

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

#starting  amazon-ssm-agent service
sudo yum install -y amazon-ssm-agent
sudo systemctl start amazon-ssm-agent
sudo systemctl enable amazon-ssm-agent


#install stress libr
sudo yum install stress-ng -y