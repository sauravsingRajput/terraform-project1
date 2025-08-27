resource "aws_instance" "webserver" {
  ami = var.ami
  count = var.number_of_instances
  instance_type = var.instance_type
  key_name = aws_key_pair.website_key_pair.id
  tags = {
    "Name" = "${var.project-name}-${count.index + 1}"
  }
  subnet_id = aws_subnet.project-sb-pub-az-1.id
  associate_public_ip_address = true
  security_groups = [
    "${aws_security_group.ssh_allow.id}",
    "${aws_security_group.http_allow.id}",
  ]  
}
