terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 6.0"
    }
  }
  
}

provider "aws" {
  region = "us-east-1"
}

provider "tls" {}


resource "tls_private_key" "datacenter_kp" {
  algorithm = "RSA"
  rsa_bits = 4096
}

data "aws_vpc" "default" {
  default = true
}

output "name" {
  value = data.aws_vpc.default.id
}

data "aws_security_group" "default" {
  name = "default"
  vpc_id = data.aws_vpc.default.id
}

output "default_sg_id" {
  value = data.aws_security_group.default.id
}

resource "aws_key_pair" "datacenter_kp" {
  key_name = "datacenter-kp"
  public_key = tls_private_key.datacenter_kp.public_key_openssh
}

resource "local_file" "private_key" {
  filename        = "datacenter-kp.pem"
  content         = tls_private_key.datacenter_kp.private_key_pem
  file_permission = "0400"
}

resource "aws_instance" "this" {
  ami = "ami-01b14b7ad41e17ba4"
  instance_type = "t2.micro"
  vpc_security_group_ids = [ data.aws_security_group.default.id ]
  key_name = aws_key_pair.datacenter_kp.key_name

  tags = {
    Name = "datacenter-ec2"
  }
}