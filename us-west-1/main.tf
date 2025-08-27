module "west_provider" {
  source = "../main/"
  region = "us-west-1"
  number_of_instances = 1
  project-name = "webapp-sub"
  vpc_cidr = "10.30.0.0/16"
  availability_zone = "us-west-1a"
  subnet_public_cidr_block = "10.30.33.0/24"
  subnet_private_cidr_block = "10.30.22.0/24"
  ami = "ami-0945610b37068d87a"
}
