provider "aws" {
  region = var.region
}

resource "aws_instance" "Demo_ec2" {
  for_each                    = { for key, value in var.subnets : key => value if value.public }
  ami                         = var.ami_id
  instance_type               = var.instance_type
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.My_sg_demo.id]
  subnet_id                   = aws_subnet.subnets[each.key].id

  tags = {
    Name = "Demo_vpc_instance"
  }
}

resource "aws_vpc" "vpc_demo" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "My_vpc"
  }
}
   
resource "aws_subnet" "subnets" {
  for_each                = var.subnets
  vpc_id                  = aws_vpc.vpc_demo.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.public
  tags = {
    Name = "${each.key}"
  }

}

resource "aws_internet_gateway" "gtw_demo" {
  vpc_id = aws_vpc.vpc_demo.id
  tags = {
    Name = "My_IGW"
  }
}

resource "aws_route_table" "route_tbl_demo" {
  vpc_id = aws_vpc.vpc_demo.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gtw_demo.id
  }
  tags = {
    Name = "My_table"
  }
}

resource "aws_route_table_association" "tbl_asso_demo" {
  for_each       = { for key, value in var.subnets : key => value if value.public }
  subnet_id      = aws_subnet.subnets[each.key].id
  route_table_id = aws_route_table.route_tbl_demo.id
}


resource "aws_security_group" "My_sg_demo" {
  vpc_id = aws_vpc.vpc_demo.id
  name   = "My_sg_demo"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}


