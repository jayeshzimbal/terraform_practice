output "ec2" {
    value = {
       public = module.ec2.ec2_ips.public_instance_public_ip
  
}
}