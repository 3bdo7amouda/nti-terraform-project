#Imported_vpc
resource "aws_vpc" "vpc_1" {
  cidr_block = var.vpc_1_cider

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_subnet" "pub_sub" {
  vpc_id     = aws_vpc.vpc_1.id
  cidr_block = var.pub_sub_cider

  tags = {
    Name = "public_subnet"
  }
}

resource "aws_subnet" "pri_sub" {
  vpc_id     = aws_vpc.vpc_1.id
  cidr_block = var.pri_sub_cider

  tags = {
    Name = "private_subnet"
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.vpc_1.id
  tags = {
    Name = "main-igw"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.vpc_1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = {
    Name = "public-route-table"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.pub_sub.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_security_group" "dynamic_sg" {
  name        = "${var.environment}-security-group"
  description = "Security group for ${var.environment} environment"
  vpc_id      = aws_vpc.vpc_1.id

  dynamic "ingress" {
    for_each = var.ingress_ports
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.value.description
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name        = "sg-${var.environment}"
    Environment = var.environment
  }
}