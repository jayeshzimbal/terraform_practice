resource "aws_instance" "ec2" {
    ami = var.ami
    instance_type = var.type
    key_name = var.key
    associate_public_ip_address = true
    tags = {
            Name = "jayesh"
                }
     connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file("C:/Users/Administrator/Downloads/nikhil.pem")
    host        = self.public_ip
  }

  provisioner "remote-exec" {
    inline = [
      "sudo yum install nginx -y",
      "sudo systemctl start nginx "
    ]
  }
}