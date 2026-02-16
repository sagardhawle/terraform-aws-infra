provider "aws" {
region = var.region  
}


# create vpc #
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  tags = {
    name = "terrafrom_vpc"
  }
  
}

# public subnet #
resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_cidr

  availability_zone = "us-east-2b"   # ✅ correct
  map_public_ip_on_launch = true

  tags = {
    Name = "Public-Subnet"
  }
}


# create private subnet #

resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_cidr

  availability_zone = "us-east-2a"   # ✅ correct

  tags = {
    Name = "Private-Subnet"
  }
}

# create internet gatway #
resource "aws_internet_gateway" "igw" {
vpc_id = aws_vpc.main.id



tags = {
  name =  "My-igw"
}
}

#create eleastic ip #
resource "aws_eip" "nat_eip" {
  domain = "vpc"
  
}


#create nate gatway#
resource "aws_nat_gateway" "nat" {
allocation_id = aws_eip.nat_eip.id
subnet_id = aws_subnet.public.id


tags = {
  name = "my-nat"
}
}

# create public routeble #
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route  {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
 tags = {
   name = "public rt"
 }

}

# associtaion public rt #
resource "aws_route_table_association" "public_assoc" {
  subnet_id = aws_subnet.public.id 
  route_table_id = aws_route_table.public_rt.id
  
}


# craete private route table #
# Private Route Table
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "Private-RT"
  }
}




# create security group #
resource "aws_security_group" "ec2_sg" {
  vpc_id = aws_vpc.main.id
  name = "ec2-sg"

ingress {
  from_port = 22
  to_port = 22
  protocol = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}

ingress {
  from_port = 80
  to_port = 80
  protocol = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}

egress {
  from_port = 0
  to_port = 0
  protocol = "-1"
  cidr_blocks = ["0.0.0.0/0"]
}

}


# create instnace #
resource "aws_instance" "public-ec2" {
  ami = var.ami_id
  instance_type = var.instance_type
  subnet_id = aws_subnet.public.id
vpc_security_group_ids = [aws_security_group.ec2_sg.id ] 

tags = {
  name = "public-ec2"
}
}