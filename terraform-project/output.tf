output "drift_tracked_ids" {
  value = join(",", [
    aws_vpc.terraform.id,
    aws_subnet.public_1.id,
    aws_subnet.public_2.id,
    aws_subnet.private_1.id,
    aws_subnet.private_2.id,
    aws_internet_gateway.ig.id,
    aws_eip.eip.id,
    aws_nat_gateway.nat.id,
    aws_route_table.public.id,
    aws_route_table.private.id,
    aws_security_group.ssh.id,
    aws_security_group.pub_ssh.id,
    aws_instance.private.id,
    aws_instance.public.id,
  ])
}
