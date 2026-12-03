terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "eu-north-1"
  profile = "lab7"
}

data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/22.04/stable/current/amd64/hvm/ebs-gp2/ami-id"
}

resource "aws_key_pair" "ansible" {
  key_name   = "lab8-ansible-key"
  public_key = file(var.public_key_path)
}

resource "aws_security_group" "lab8_sg" {
  name        = "lab8-ansible-sg"
  description = "Security group for Ansible Lab 8"

  ingress {
    description = "SSH from administrator"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "HTTP from administrator"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "HTTP between lab servers"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "servers" {
  for_each = toset(["lb01", "app01", "app02"])

  ami                    = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.ansible.key_name
  vpc_security_group_ids = [aws_security_group.lab8_sg.id]

  tags = {
    Name = each.key
  }
}

output "server_public_ips" {
  value = {
    for name, instance in aws_instance.servers :
    name => instance.public_ip
  }
}