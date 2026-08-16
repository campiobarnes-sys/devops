terraform {
 required_providers {
 aws = {
 source = "hashicorp/aws"
 version = ">= 4.0"
 }
 }
 backend "s3" {
    bucket = "kbarnes-tfstate-secondfront"
    key    = "terraform.tfstate"
    region = "us-east-1"
}
}
provider "aws" {
 region = var.region
}
resource "aws_instance" "server" {
 ami = "ami-06e78a71af43ef21a" # from AWS AMI catalog
 instance_type = "t2.micro"
 connection {
 type = "ssh"
 host = self.public_ip
 user = "ubuntu"
 private_key = var.private_key
 timeout = "4m"
 }
 tags = {
 Name = "deploy-vm"
 }
 key_name = aws_key_pair.deployer.key_name
 vpc_security_group_ids = [aws_security_group.main_group.id]
 iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
}
resource "aws_key_pair" "deployer" {
 key_name = var.key_name
 public_key = var.public_key
}
resource "aws_security_group" "main_group" {
 name = "main-group"
 egress {
 from_port = 0
 to_port = 0
 protocol = "-1"
 cidr_blocks = ["0.0.0.0/0"]
 ipv6_cidr_blocks = ["::/0"]
 }
 ingress {
 description = "SSH"
 from_port = 22
 to_port = 22
 protocol = "tcp"
 cidr_blocks = ["0.0.0.0/0"]
 }
 ingress {
 description = "HTTP"
 from_port = 80
 to_port = 80
 protocol = "tcp"
 cidr_blocks = ["0.0.0.0/0"]
 }
}
resource "aws_iam_instance_profile" "ec2_profile" {
 name = "ec2-profile"
 role = "ecr-ecr-auth" # the IAM role you created manually above
}
output "instance_public_ip" {
 value = aws_instance.server.public_ip
 sensitive = true
}