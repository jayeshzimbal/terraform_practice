resource "aws_instance" "jenkins" {
  ami           = "ami-0e670eb768a5fc3d4"
  instance_type = "t2.micro"
  key_name      = "Mykey"

  user_data = file("user_data.sh")

  tags = {
    Name = "jenkinsEc2"
  }
}
