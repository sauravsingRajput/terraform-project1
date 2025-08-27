resource "aws_security_group" "ssh_allow" {
  name = "${var.project-name}-ssh-allow"
  vpc_id = aws_vpc.project-vpc.id
  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    from_port = 0
    to_port = 0
    protocol = -1
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    "Name" = "allow_ssh from anyhere"
  }
}


resource "aws_security_group"  "http_allow" {
  name = "${var.project-name}-http-allow"
  vpc_id = aws_vpc.project-vpc.id
  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    "Name" = "allow_http from anyhere"
  }
}
