provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "github.com/ericdahl/tf-module-vpc"
}

data "aws_ssm_parameter" "amazon_linux_2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-6.1-x86_64"
}


resource "aws_key_pair" "default" {
  key_name   = "tf-ec2"
  public_key = var.public_key
}

resource "aws_instance" "default" {
  subnet_id     = module.vpc.subnet_public1
  ami           = data.aws_ssm_parameter.amazon_linux_2023_ami.value
  instance_type = "t2.medium"

  vpc_security_group_ids = [
    module.vpc.sg_allow_egress,
    module.vpc.sg_allow_22,
    module.vpc.sg_allow_80,
  ]

  ipv6_address_count = 1

  key_name = aws_key_pair.default.key_name
}

