resource "aws_vpc" "project_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "project_vpc"
  }
}
resource "aws_subnet" "project_privatesubnet1" {
    vpc_id = aws_vpc.project_vpc.id
    cidr_block = "10.0.0.0/24"
    availability_zone = "ap-south-1a"
    map_public_ip_on_launch = "false"
  tags = {
    Name = "project_privatesubnet1"
    "kubernetes.io/cluster/project_cluster"  = "shared"
    "kubernetes.io/role/internal-elb"        = "1"
  }
}
resource "aws_subnet" "project_privatesubnet2" {
    vpc_id = aws_vpc.project_vpc.id
    cidr_block = "10.0.0.16/24"
    availability_zone = "ap-south-1b"
    map_public_ip_on_launch = "false"
  tags = {
    Name = "project_privatesubnet2"
    "kubernetes.io/cluster/project_cluster"  = "shared"
    "kubernetes.io/role/internal-elb"        = "1"
  }
}
resource "aws_subnet" "project_publicsubnet" {
    vpc_id = aws_vpc.project_vpc.id
    cidr_block = "10.0.0.32/24"
    availability_zone = "ap-south-1a"
    map_public_ip_on_launch = "true"
  tags = {
    Name = "project_publicsubnet"
  }
}
resource "aws_internet_gateway" "project_igw" {
    vpc_id = aws_vpc.project_vpc.id
    tags = {
    Name = "project_igw"
  }
}
resource "aws_route_table" "project_publicrt" {
    vpc_id = aws_vpc.project_vpc.id
    route{
       cidr_block="0.0.0.0/0"
       gateway_id = aws_internet_gateway.project_igw.id
    }
    tags = {
    Name = "public_rt"
  }
}
resource "aws_route_table_association" "project_rta" {
     subnet_id = aws_subnet.project_publicsubnet.id
     route_table_id = aws_route_table.project_publicrt.id
}

resource "aws_eip" "nat" {}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.project_publicsubnet.id
}
resource "aws_route_table" "project_privatert" {
  vpc_id=aws_vpc.project_vpc.id
  route{
   cidr_block = "0.0.0.0/0"
   nat_gateway_id         = aws_nat_gateway.nat.id
  }
  tags = {
    Name = "private_rt"
  }
}
resource "aws_route_table_association" "private_assoc1" {
  subnet_id      = aws_subnet.project_privatesubnet1.id
  route_table_id = aws_route_table.project_privatert.id
}
resource "aws_route_table_association" "private_assoc2" {
  subnet_id      = aws_subnet.project_privatesubnet2.id
  route_table_id = aws_route_table.project_privatert.id
}