data "aws_vpc" "us-east-1" {
  provider = aws.east
  id = var.us-east-1-vpc-id
}

data "aws_vpc" "us-west-1" {
  provider = aws.west
  id = var.us-west-1-vpc-id
}

data "aws_route_table" "rt-us-west-1" {
  provider = aws.west
  subnet_id = var.us-west-1-pri-subnet
}

data "aws_route_table" "rt-us-east-1" {
  provider = aws.east
  subnet_id = var.us-east-1-pri-subnet
}

data "aws_instance" "us-west-1" {
  provider = aws.west
  filter {
    name = "instance-state-name"
    values = ["running"]
  }
  filter {
    name   = "tag:Name"
    values = ["webapp*"]  # Match all names
  }
}

data "aws_instance" "us-east-1" {
  provider = aws.east
  filter {
    name = "instance-state-name"
    values = ["running"]
  }
  filter {
    name   = "tag:Name"
    values = ["webapp*"]  # Match all names
  }
}

resource "aws_vpc_peering_connection" "requestor" {
  provider = aws.east
  vpc_id = data.aws_vpc.us-east-1.id
  peer_region = "us-west-1"
  peer_vpc_id = data.aws_vpc.us-west-1.id
  tags = {
    "Name" = "vpc_peering_website"
  }
}

resource "aws_vpc_peering_connection_accepter" "acceptor" {
  provider = aws.west
  vpc_peering_connection_id = aws_vpc_peering_connection.requestor.id
  auto_accept = true
  tags = {
    "Name" = "vpc_peering_website"
  }
}


resource "aws_route" "res-rt-us-west-1" {
  provider = aws.west
  route_table_id = data.aws_route_table.rt-us-west-1.id
  destination_cidr_block = data.aws_vpc.us-east-1.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.requestor.id
} 

resource "aws_route" "res-rt-us-east-1" {
  provider = aws.east
  route_table_id = data.aws_route_table.rt-us-east-1.id
  destination_cidr_block = data.aws_vpc.us-west-1.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.requestor.id
}

resource "aws_security_group"  "ping_allow_east" {
  provider = aws.east
  name = "ping-allow"
  vpc_id = data.aws_vpc.us-east-1.id
  ingress {
    from_port = -1
    to_port = -1
    protocol = "icmp"
    #cidr_blocks = ["${data.aws_vpc.us-west-1.cidr_block}"]
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    "Name" = "allow_ping from anyhere"
  }
}

resource "aws_security_group"  "ping_allow_west" {
  provider = aws.west
  name = "ping-allow"
  vpc_id = data.aws_vpc.us-west-1.id
  ingress {
    from_port = -1
    to_port = -1
    protocol = "icmp"
    #cidr_blocks = ["${data.aws_vpc.us-east-1.cidr_block}"]
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    "Name" = "allow_ping from anyhere"
  }
}

resource "aws_network_interface_sg_attachment" "sg_attachment_west" {
  provider = aws.west
  security_group_id    = aws_security_group.ping_allow_west.id
  network_interface_id = data.aws_instance.us-west-1.network_interface_id
}

resource "aws_network_interface_sg_attachment" "sg_attachment_east" {
  provider = aws.east
  security_group_id    = aws_security_group.ping_allow_east.id
  network_interface_id = data.aws_instance.us-east-1.network_interface_id
}


