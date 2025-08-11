provider "aws" {
    region = "eu-west-2"
}

resource "aws_vpc" "eks_vpc" {
    cidr_block           = "10.0.0.0/16"
    enable_dns_support   = true
    enable_dns_hostnames = true
    tags = {
        Name = "main-vpc"
    }
}


resource "aws_subnet" "public_1" {
    vpc_id                  = aws_vpc.eks_vpc.id
    cidr_block              = "10.0.1.0/24"
    map_public_ip_on_launch = true
    availability_zone       = "eu-west-2a"
    tags = {
        Name = "public-subnet-1"
    }
}

resource "aws_subnet" "public_2" {
    vpc_id                  = aws_vpc.eks_vpc.id
    cidr_block              = "10.0.2.0/24"
    availability_zone       = "eu-west-2b"
    tags = {
        Name = "public-subnet-2"
    }
}

resource "aws_subnet" "private_1" {
    vpc_id            = aws_vpc.eks_vpc.id
    cidr_block        = "10.0.3.0/24"
    availability_zone = "eu-west-2a"
    tags = {
        Name = "private-subnet-1"
    }
}

resource "aws_subnet" "private_2" {
    vpc_id            = aws_vpc.eks_vpc.id
    cidr_block        = "10.0.4.0/24"
    availability_zone = "eu-west-2b"
    tags = {
        Name = "private-subnet-2"
    }
}

resource "aws_route_table" "public" {
    vpc_id = aws_vpc.eks_vpc.id
    
    route = []

    tags = {
        Name = "public-route-table"
    }
}


resource "aws_route_table" "private" {
    vpc_id = aws_vpc.eks_vpc.id
    
    route = []

    tags = {
        Name = "private-route-table"
    }
}


resource "aws_route_table_association" "public_1" {
    subnet_id      = aws_subnet.public_1.id
    route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_2" {
    subnet_id      = aws_subnet.public_2.id
    route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private_1" {
    subnet_id      = aws_subnet.private_1.id
    route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_2" {
    subnet_id      = aws_subnet.private_2.id
    route_table_id = aws_route_table.private.id
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.eks_vpc.id

  tags = {
    Name = "igw"
  }
}

resource "aws_route" "public-internet-route" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_eip" "nat" {
    domain = "vpc"
}

resource "aws_nat_gateway" "nat" {
    allocation_id = aws_eip.nat.id
    subnet_id     = aws_subnet.public_1.id
    tags = {
        Name = "main-nat-gateway"
    }

    depends_on = [aws_internet_gateway.igw]
}






