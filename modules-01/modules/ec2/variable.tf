variable "pri_ami" {
    description = "private ec2 ami"
    type = string
    default = "ami-0960c2f9139091f16"
}
variable "pri_type" {
    description = "private ec2 type"
    type = string
    default = "t3.micro"
}
variable "pub_ami" {
    description = "public ec2 ami"
    type = string
    default = "ami-0960c2f9139091f16"
}
variable "pub_type" {
  description = "public ec2 type"
  type = string
  default = "t3.micro"
}
variable "pri_key" {
    description = "private ec2 key"
    type = string
    default = "nikhil"
  
}
variable "pub_key" {
    description = "public ec2 key"
    type = string
    default = "nikhil"
  
}