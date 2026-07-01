provider "aws" {
    region = "us-west-1"
}

variable "cidr_blocks" {
  description = "cidr blocks and name tags for vpcs and subnets"
  type = list(object({
    cidr_block = string,
    name = string
  }))
}

variable avail_zone {
    
}

# variable "vpc_cidr_block" {
#     description = "vpc cidr block"
# }

variable "environment" {
    description = "deployment environment"
}

resource "aws_vpc" "dev-vpc" {
    cidr_block = var.cidr_blocks[0].cidr_block
    tags = {
        Name: var.cidr_blocks[0].name,
    }
}

resource "aws_subnet" "dev-subnet-1" {
    vpc_id = aws_vpc.dev-vpc.id
    cidr_block = var.cidr_blocks[1].cidr_block
    availability_zone = "us-west-1a"
    tags = {
        Name: var.cidr_blocks[1].name
    }
}

output dev-vpc-id {
  value       = aws_vpc.dev-vpc.id
  sensitive   = true
  description = "outputs id for dev vpc"
  depends_on  = []
}

output dev-subnet-id {
  value       = aws_subnet.dev-subnet-1.id
  sensitive   = true
  description = "outputs id for dev subnet 1"
  depends_on  = []
}

