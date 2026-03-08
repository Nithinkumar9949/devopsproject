output "vpc_id" {
    value = aws_vpc.project_vpc.id
}
output "subnet_ids" {
    value =[aws_subnet.project_privatesubnet1.id, aws_subnet.project_privatesubnet2.id]
}