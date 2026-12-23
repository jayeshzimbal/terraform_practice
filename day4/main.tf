resource "aws_instance" "linux" {
  ami           = var.aws_ami
  instance_type = var.aws_ec2_type
  key_name = var.key

  tags = {
    Name = "terraform"
  }
}
resource "aws_vpc" "main" {
  cidr_block       = var.vpc_cidr
  
  tags = {
    Name = "terraform-vpc"
  }
}

resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.0.0/25"

  tags = {
    Name = "sub-1"
  }
}
resource "aws_subnet" "mains"{
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/25"

  tags = {
    Name = "sub-2"
  }
}
