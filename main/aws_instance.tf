resource "aws_instance" "webserver" {
  ami           = var.ami
  count         = var.number_of_instances
  instance_type = var.instance_type
  key_name      = aws_key_pair.website_key_pair.id
  tags = {
    "Name" = "${var.project-name}-${count.index + 1}"
  }
  subnet_id = aws_subnet.project-sb-pri-az-1.id
  security_groups = [
    aws_security_group.ssh_allow.id,
    aws_security_group.http_allow.id,
    aws_security_group.allow_bastion.id
  ]
}

resource "aws_security_group" "allow_bastion" {
  vpc_id = aws_vpc.project-vpc.id
  ingress {
    from_port   = 22
    to_port     = 22
    cidr_blocks = ["${aws_instance.bastion_host.private_ip}/32"]
    protocol    = "tcp"
  }
  tags = {
    "Name" = "allow_bastion"
  }
}

resource "aws_security_group" "bastion_sg" {
  vpc_id = aws_vpc.project-vpc.id
  ingress {
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = -1
  }
  tags = {
    "Name" = "bastion_sg"
  }
}

resource "aws_instance" "bastion_host" {
  ami                         = var.ami
  instance_type               = var.instance_type
  associate_public_ip_address = true
  key_name                    = aws_key_pair.website_key_pair.id
  tags = {
    "Name" = "bastion_host"
  }
  subnet_id = aws_subnet.project-sb-pub-az-1.id
  security_groups = [
    aws_security_group.ssh_allow.id,
    aws_security_group.bastion_sg.id
  ]
}

