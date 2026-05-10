provider "aws" {
  region = "us-east-1"
}

data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_security_group" "devops_sg" {

  name = "devops-security-group"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "tls_private_key" "mykey" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "generated_key" {

  key_name   = "terraform-key"

  public_key = tls_private_key.mykey.public_key_openssh
}

resource "local_file" "pem_file" {

  content  = tls_private_key.mykey.private_key_pem

  filename = "terraform-key.pem"
}

resource "aws_instance" "devops_server" {

  ami           = data.aws_ami.amazon_linux.id

  instance_type = "t3.micro"

  key_name = aws_key_pair.generated_key.key_name

  vpc_security_group_ids = [
    aws_security_group.devops_sg.id
  ]

  user_data = file("userdata.sh")

  tags = {
    Name = "Python-DevOps-Server"
  }
}