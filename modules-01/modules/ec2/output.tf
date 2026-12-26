output "ec2_ips" {
  value = {
    private_instance_private_ip = aws_instance.private.private_ip
    public_instance_public_ip   = aws_instance.public.public_ip
    public_instance_private_ip  = aws_instance.public.private_ip
  }
}
