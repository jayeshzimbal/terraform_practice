#!/bin/bash

# Update system
yum update -y

# Install Java 17 (Amazon Linux)
yum install -y java-17-amazon-corretto

# Add Jenkins repo
wget -O /etc/yum.repos.d/jenkins.repo \
https://pkg.jenkins.io/redhat-stable/jenkins.repo

# Import Jenkins GPG key
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

# Install Jenkins
yum install -y jenkins

# Start Jenkins
systemctl start jenkins
systemctl enable jenkins
