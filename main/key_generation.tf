resource "tls_private_key" "tls_key_generator" {
  algorithm = "RSA"
  rsa_bits = 4096
}

resource "aws_key_pair" "website_key_pair" {
  key_name = "website_key_pair"
  public_key = tls_private_key.tls_key_generator.public_key_openssh
}

resource "local_file" "private_key_downloader" {
  content = tls_private_key.tls_key_generator.private_key_openssh
  filename = var.private_key
  file_permission = 0400
}
