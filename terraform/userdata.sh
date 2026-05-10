#!/bin/bash

yum update -y

yum install docker git -y

systemctl start docker

systemctl enable docker

usermod -aG docker ec2-user

cd /home/ec2-user

git clone https://github.com/Surya8442/python-devops-project.git

cd python-devops-project

docker build -t flask-app .

docker run -d -p 5000:5000 flask-app