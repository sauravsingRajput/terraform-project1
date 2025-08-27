variable "region" {
  default = "us-east-1"
}

variable "project-name" {
  default = "webapp"
}

variable "vpc_cidr" {
  default = "10.20.0.0/16"
}

variable "availability_zone" {
  default = "us-east-1a"
}

variable "subnet_public_cidr_block" {
  default = "10.20.33.0/24"
}

variable "subnet_private_cidr_block" {
  default = "10.20.22.0/24"
}

variable "cidr_anyone" {
  default = "0.0.0.0/0"
}

variable "ami" {
  default = "ami-00ca32bbc84273381"
}

variable "instance_type" {
  default = "t2.micro"
}

variable "private_key" {
  default = "website_private_key.pem"
}

variable "number_of_instances" {
  default = 1
}
