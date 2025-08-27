#create VPC
# create Internet GW

resource "aws_vpc" "project-vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "${var.project-name}-vpc"
  }
}

resource "aws_subnet" "project-sb-pub-az-1" {
  vpc_id = aws_vpc.project-vpc.id
  cidr_block = var.subnet_public_cidr_block
  availability_zone = var.availability_zone
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.project-name}-public"
  }
}

resource "aws_subnet" "project-sb-pri-az-1" {
  vpc_id = aws_vpc.project-vpc.id
  cidr_block = var.subnet_private_cidr_block
  availability_zone = var.availability_zone
  tags = {
    Name = "${var.project-name}-private"
  }
}

resource "aws_internet_gateway" "project-ig" {
  vpc_id = aws_vpc.project-vpc.id
  tags = {
    Name = "${var.project-name}-ig"
  }
}

resource "aws_route_table" "project-rt" {
  vpc_id = aws_vpc.project-vpc.id
  route {
    cidr_block = var.cidr_anyone
    gateway_id = aws_internet_gateway.project-ig.id
  }
  tags = {
    Name = "${var.project-name}-rt"
  }
}

resource "aws_route_table" "private-rt" {
  vpc_id = aws_vpc.project-vpc.id

  # since this is exactly the route AWS will create, the route will be adopted
  route {
    cidr_block = var.vpc_cidr
    gateway_id = "local"
  }
  tags = {
    Name = "${var.project-name}-private-rt"
  }
}

resource "aws_route_table_association" "rt-associate-public" {
  subnet_id = aws_subnet.project-sb-pub-az-1.id 
  route_table_id = aws_route_table.project-rt.id
}

resource "aws_route_table_association" "rt-associate-private" {
  subnet_id = aws_subnet.project-sb-pri-az-1.id
  route_table_id = aws_route_table.private-rt.id
}

resource "local_file" "store_data"  { 
  content = <<EOF
    variable "${var.region}-vpc-id" {
      default = "${aws_vpc.project-vpc.id}"
    }
    variable "${var.region}-pri-subnet" {
      default = "${aws_subnet.project-sb-pri-az-1.id}"
    }
  EOF
  filename = "../vpc-peering/vpc-output-${var.region}.tf"
}
