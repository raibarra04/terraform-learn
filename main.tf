provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "myapp-vpc" {
    cidr_block = var.vpc_cidr_blocks
    tags = {
        Name: "${var.env_prefix}-vpc"
    }
}

module "myapp-subnet" {
    source = "./modules/subnet"
    subnet_cidr_block = var.subnet_cidr_block
    avail_zone = var.avail_zone
    env_prefix = var.env_prefix
    vpc_id = aws_vpc.myapp-vpc.id
    default_route_table_id = aws_vpc.myapp-vpc.default_route_table_id
}

resource "aws_security_group" "myapp-sg" {
    name = "myapp-sg"
    description = "Allow TLS inbound traffic and all outbound traffic"
    vpc_id = aws_vpc.myapp-vpc.id

    tags = {
        Name = "${var.env_prefix}-myapp-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "myapp-allow-ssh-ipv4" {
    security_group_id = aws_security_group.myapp-sg.id
    cidr_ipv4         = var.my_ip
    from_port         = 22
    ip_protocol       = "TCP"
    to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "myapp-allow-tls-ipv4" {
    security_group_id = aws_security_group.myapp-sg.id
    cidr_ipv4         = "0.0.0.0/0"
    from_port         = 8080
    ip_protocol       = "TCP"
    to_port           = 8080
}

resource "aws_vpc_security_group_egress_rule" "myapp-allow-all-traffic-ipv4" {
    security_group_id = aws_security_group.myapp-sg.id
    cidr_ipv4         = "0.0.0.0/0"
    ip_protocol       = "-1" # semantically equivalent to all ports
}

data "aws_ami" "latest-amazon-linux-image" {
    most_recent = true
    owners = ["amazon"]
    filter {
        name = "name"
        values = ["amzn2-ami-kernel-*-x86_64-gp2"]
    }
    filter {
        name = "virtualization-type"
        values = ["hvm"]
    }
}

resource "aws_key_pair" "ssh-key" {
    key_name = "server-key"
    public_key = file(var.public_key_location)
}

resource "aws_instance" "myapp-server" {
    ami = data.aws_ami.latest-amazon-linux-image.id
    instance_type = var.instance_type
    
    subnet_id = module.myapp-subnet.subnet.id
    vpc_security_group_ids = [aws_security_group.myapp-sg.id]
    availability_zone = var.avail_zone  

    associate_public_ip_address = true
    key_name = aws_key_pair.ssh-key.key_name

    user_data = file("entry-script.sh")

    user_data_replace_on_change = true

    tags = {
        Name: "${var.env_prefix}-server"
    }
}