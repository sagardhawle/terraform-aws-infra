
output "vpc_id" {
value = aws_vpc.main.id 
}

output "public_subnet" {
    value = aws_subnet.public.id
  
}

output "private_sbnet" {
value = aws_subnet.private.id  
}



output "ec2_public-ip" {
    value = aws_instance.public-ec2.public_ip
  
}


output "nat_gateway" {
    value = aws_nat_gateway.nat.id
  
}