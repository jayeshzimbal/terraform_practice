output "vpc_id" {
    value = {
        vpc = aws_vpc.terraform.vpc_id
    }
  
}