output "ec2_output" {
    value = {
        public = module.ec2_.public_ip
    }
  
}