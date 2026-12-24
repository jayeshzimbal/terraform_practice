variable "vpc" {
    description = "vpc cidr"
    type = string
  
}
variable "pub_sub_2" {
    description = "subnet cidr"
    type = string
  
}
variable "pub_subnet_2" {
    description = "public subnet avaibalityzone"
    type = string
  
}
variable "pub_sub_1" {
    description = "public subnet cidr"
    type = string
}
variable "pub_subnet_1" {
    description = "avaibilityzone"
    type = string
}
variable "pri_subnet_1" {
    description = "avaibalityzone"
    type = string
}
variable "pri_subnet_2" {
    description = "avaibalityzone"
    type = string
  
}

variable "pri_sub_1" {
    description = "private subnet cidr"
    type = string
}
variable "pri_sub_2" {
    description = "private subnet 2 cidr"
    type = string
  
}
variable "ec2_pub" {
    type = string
    description = "ec2 ami"
  
}
variable "ec2_pri" {
    type = string
    description = "private ec2 ami"
  
}
variable "ec2_pri_" {
    description = "private ec2 type"
    type = string
}
variable "ec2_pub_" {
    description = "public ec2 type"
    type = string
  
}
