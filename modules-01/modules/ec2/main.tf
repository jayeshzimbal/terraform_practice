resource "aws_instance" "private" {
    ami = var.pri_ami
    instance_type = var.pri_type
    key_name = var.pri_key
    subnet_id = ""
    associate_public_ip_address = false
    vpc_security_group_ids = []
    
        tags = {
      name ="private" 
    }
}

resource "aws_instance" "public"{
    ami = var.pub_ami
    instance_type = var.pub_type
    associate_public_ip_address = true
    key_name = var.pub_key
    subnet_id = ""
    vpc_security_group_ids = [  ]
    
    tags ={
        name="public"
    }
}