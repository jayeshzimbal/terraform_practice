variable "ami" {
    description = "ec2 ami"
    type = string
    default = "ami-0960c2f9139091f16"
  
}
variable "key" {
    description = "ec2 key"
    type = string
    default = "nikhil"

  
}
variable "type" {
    description = "ec2 type"
    type = string
    default = "t3.micro"
  
}