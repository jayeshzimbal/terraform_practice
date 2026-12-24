resource "aws_vpc" "main" {
  cidr_block       = var.vpc

  tags = {
    Name = "terraform"
  }
}

resource "aws_subnet" "public_1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.pub_sub_1
  availability_zone = var.pri_subnet_1

  tags = {
    Name = "public_1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.pub_sub_2
  availability_zone = var.pub_subnet_2

  tags = {
    Name = "public_2"
  }
}

resource "aws_subnet" "private_1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.pri_sub_1
  availability_zone = var.pri_subnet_1

  tags = {
    Name = "private_1"
  }
}

resource "aws_subnet" "private_2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.pri_sub_2
  availability_zone = var.pri_subnet_2

  tags = {
    Name = "private_2"
  }
}

############ security group ###########

resource "aws_security_group" "basion" {
  name        = "basion_ssh"
  description = "Allow ssh inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "allow_ssh"
  }
}

resource "aws_vpc_security_group_ingress_rule" "basion_ssh" {
  security_group_id = aws_security_group.basion.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.basion.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

resource "aws_instance" "basion" {
  ami           = var.ec2_pub
  instance_type = var.ec2_pub_
  subnet_id = aws_subnet.public_1.id
  key_name = "nikhil"
  associate_public_ip_address = true
  vpc_security_group_ids = [aws_security_group.basion.id]

  tags = {
    Name = "basion"
  }
}

resource "aws_security_group" "private" {
  name        = "private-ssh"
  description = "Allow ssh inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "private"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.private.id
  referenced_security_group_id = aws_security_group.basion.id 
  ip_protocol       = "tcp"
  to_port           = 22
  from_port = 22
}

resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.private.id
  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "-1"
}
resource "aws_instance" "private" {
  ami           = var.ec2_pri
  instance_type = var.ec2_pri_
  subnet_id = aws_subnet.private_1.id
  key_name = "nikhil"
  associate_public_ip_address = false
  vpc_security_group_ids = [aws_security_group.private.id]

  tags = {
    Name = "private"
  }
}

resource "aws_eip" "nat" {
    domain = "vpc"
    depends_on = [ aws_internet_gateway.gw ]
    
}
resource "aws_nat_gateway" "example" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_1.id

  tags = {
    Name = "gw NAT"
  }

  depends_on = [aws_internet_gateway.gw]
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }


  tags = {
    Name = "public"
  }
}

resource "aws_route_table_association" "example" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "example_" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.example.id
  }


  tags = {
    Name = "private"
  }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}