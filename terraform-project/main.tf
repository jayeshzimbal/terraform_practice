resource "aws_vpc" "terraform" {
    cidr_block = "10.0.0.0/16"
    tags = {
      Name = "terraform"
    }
}
resource "aws_subnet" "public_1" {
    cidr_block = "10.0.0.0/24"
    vpc_id = aws_vpc.terraform.id
    availability_zone = "ap-south-1a"
    tags = {
      Name = "public-1"
    }
}
resource "aws_subnet" "public_2" {
    cidr_block = "10.0.1.0/24"
    vpc_id = aws_vpc.terraform.id
    availability_zone = "ap-south-1b"
    tags = {
      Name = "public-2"
    }
}
resource "aws_subnet" "private_1" {
    cidr_block = "10.0.2.0/24"
    vpc_id = aws_vpc.terraform.id
    availability_zone = "ap-south-1a"
    tags = {
      Name = "private-1"
    }
}
resource "aws_subnet" "private_2" {
    cidr_block = "10.0.3.0/24"
    vpc_id = aws_vpc.terraform.id
    availability_zone = "ap-south-1b"
    tags = {
      Name = "private-2"
    }
}

#### nat & IG ######


resource "aws_internet_gateway" "ig" {
    vpc_id = aws_vpc.terraform.id
    tags = {
      Name = "terraform"
    }
  
}
resource "aws_eip" "eip" {
    domain = "vpc"
}
resource "aws_nat_gateway" "nat" {
    subnet_id = aws_subnet.public_1.id
    depends_on = [ aws_internet_gateway.ig ]
    allocation_id = aws_eip.eip.id 
    tags = {
      Name = "tf_nat"
    }
}


##### rout table & rout ######

resource "aws_route_table" "public" {
    vpc_id = aws_vpc.terraform.id
    route  {
            cidr_block = "0.0.0.0/0"
            gateway_id = aws_internet_gateway.ig.id
        }

        tags = {
            Name = "public"
        }        
}
resource "aws_route_table" "private" {
    vpc_id = aws_vpc.terraform.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat.id
        
    }
    tags = {
      Name = "private"
    }
}
resource "aws_route_table_association" "private" {
subnet_id = aws_subnet.private_1.id
route_table_id = aws_route_table.private.id
}  
resource "aws_route_table_association" "private_2" {
subnet_id = aws_subnet.private_2.id
route_table_id = aws_route_table.private.id
}  
resource "aws_route_table_association" "public" {
subnet_id = aws_subnet.public_1.id
route_table_id = aws_route_table.public.id
}  
resource "aws_route_table_association" "public_2" {
subnet_id = aws_subnet.public_2.id
route_table_id = aws_route_table.public.id
}  


######## security groups #########


resource "aws_security_group" "ssh" {
  name        = "allow_ssh"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.terraform.id

  tags = {
    Name = "private"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_ipv4" {
  security_group_id = aws_security_group.ssh.id
  referenced_security_group_id = aws_security_group.pub_ssh.id
#   cidr_ipv4         = aws_vpc.terraform.cidr_block
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.ssh.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

resource "aws_security_group" "pub_ssh" {
  name        = "allow_tls"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.terraform.id

  tags = {
    Name = "public"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_public" {
  security_group_id = aws_security_group.pub_ssh.id
#   cidr_ipv4         = aws_vpc.terraform.cidr_block
  cidr_ipv4 = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.pub_ssh.id
  cidr_ipv4         ="0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}


resource "aws_vpc_security_group_egress_rule" "allow_all_traffic" {
  security_group_id = aws_security_group.pub_ssh.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}


######### ec2 ########

resource "aws_instance" "private" {
    ami = "ami-0960c2f9139091f16"
    instance_type = "t3.small"
    key_name = "nikhil"
    associate_public_ip_address = false
    vpc_security_group_ids = [aws_security_group.ssh.id]
    subnet_id = aws_subnet.private_1.id

    tags = {
      Name = "private_ec2"
    }
}
resource "aws_instance" "public" {
    ami = "ami-0960c2f9139091f16"
    instance_type = "t3.small"
    key_name = "nikhil"
    associate_public_ip_address = true
    subnet_id = aws_subnet.public_1.id
    vpc_security_group_ids = [aws_security_group.pub_ssh.id]

    tags = {
      Name = "public_ec2"
    }
}