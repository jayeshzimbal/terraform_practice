variable "aws_ami" {
  description = "linux ec2 ami"
  type = string
}
variable "aws_ec2_type" {
    description = "ec2 type"
    type = string
}
variable "key" {
    description = "key of the ec2"
    type = string
  
}
variable "vpc_cidr"{
  description = "vpc cidr"
  type = string
}