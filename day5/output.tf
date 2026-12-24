output "public_ips" {
  value = {
    private_ip = aws_instance.private.private_ip
  }
}