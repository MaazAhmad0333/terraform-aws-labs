resource "aws_vpc" "lab4" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true # Required for EFS DNS names

  tags = {
    Name  = "bootcamp-lab4-vpc"
    Owner = var.student_name
  }
}

resource "aws_internet_gateway" "lab4" {
  vpc_id = aws_vpc.lab4.id

  tags = {
    Name = "bootcamp-lab4-igw"
  }
}

# Public subnet (hosts the NAT Gateway)
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.lab4.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "bootcamp-lab4-public-a"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab4.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab4.id
  }

  tags = {
    Name = "bootcamp-lab4-public-rt"
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

# 1 NAT Gateway for the lab (cheaper than 1 per AZ)
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "bootcamp-lab4-nat-eip"
  }
}

resource "aws_nat_gateway" "lab4" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_a.id
  depends_on    = [aws_internet_gateway.lab4]

  tags = {
    Name = "bootcamp-lab4-nat"
  }
}

# Private app subnets across 2 AZs
resource "aws_subnet" "app_a" {
  vpc_id            = aws_vpc.lab4.id
  cidr_block        = "10.0.10.0/24"
  availability_zone = "ap-south-1a"

  tags = {
    Name = "bootcamp-lab4-app-a"
  }
}

resource "aws_subnet" "app_b" {
  vpc_id            = aws_vpc.lab4.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "ap-south-1b"

  tags = {
    Name = "bootcamp-lab4-app-b"
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.lab4.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.lab4.id
  }

  tags = {
    Name = "bootcamp-lab4-private-rt"
  }
}

resource "aws_route_table_association" "app_a" {
  subnet_id      = aws_subnet.app_a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "app_b" {
  subnet_id      = aws_subnet.app_b.id
  route_table_id = aws_route_table.private.id
}