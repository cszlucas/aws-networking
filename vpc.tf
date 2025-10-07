resource "aws_vpc" "vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "AWSCookbookVPC"
  }
  enable_dns_support   = true
  enable_dns_hostnames = true
}

# Create a route table for the public subnet and add a route to the Internet Gateway. A public subnet has a route to an Internet Gateway.
resource "aws_route_table" "route_table_public_subnet" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    Name = "route_table_public_subnet"
  }
  route {
    cidr_block = "0.0.0.0/0" # This route associated with IGW is considered a public subnet.
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table" "route_table_private_subnet" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    Name = "route_table_private_subnet"
  }
}
# aws ec2 describe-availability-zones --region us-east-1

# A subnet must have a non-overlapping CIDR range
resource "aws_subnet" "public_subnet" {
  cidr_block              = "10.0.10.0/25" # The remaining 8 bits are for host addresses. Allocates 2^7 IP addresses for this subnet. 
  # Subnet range: 10.0.10.0 → 10.0.10.127
  vpc_id                  = aws_vpc.vpc.id
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true #Automatically assigns public IPs to instances launched in this subnet
  tags = {
    Name = "public_subnet"
  }
}

resource "aws_subnet" "private_subnet" {
  cidr_block        = "10.0.10.128/25" # 10.0.10.128 - 10.0.10.255
  vpc_id            = aws_vpc.vpc.id
  availability_zone = "us-east-1a"

  tags = {
    Name = "private_subnet"
  }
}

# Each subnet in your VPC must be associated with a route table, which controls the routing for the subnet.
resource "aws_route_table_association" "public_subnet_associate" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.route_table_public_subnet.id
}

resource "aws_route_table_association" "private_subnet_associate" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.route_table_private_subnet.id
}

# Need to connect ec2 inside subnet to public network via gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "gatewayIGW"
  }
}

# NAT Gateways require internet access, so they must be in a public subnet
# resource "aws_nat_gateway" "nat_gw" {
#   allocation_id = aws_eip.eip.id
#   subnet_id     = aws_subnet.public_subnet.id
  
#   tags = {
#     Name = "exercise2-nat-gw"
#   }

#   # To ensure proper ordering, add an explicit dependency on the Internet Gateway
#   depends_on = [aws_internet_gateway.igw]
# }

# # Update the private route table to route internet-bound traffic through the NAT Gateway.

# resource "aws_route" "private_internet_route" {
#   route_table_id         = aws_route_table.route_table_private_subnet.id
#   destination_cidr_block = "0.0.0.0/0"
#   nat_gateway_id         = aws_nat_gateway.nat_gw.id
# }
