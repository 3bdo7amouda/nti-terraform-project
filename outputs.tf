output "vpc_id" {
  description = "VPC ID from module"
  value       = module.subnet.vpc_id
}

output "public_subnet_id" {
  value = module.subnet.pub_subnet_id
}

output "private_subnet_id" {
  value = module.subnet.pri_subnet_id
}

output "public_instance_ip" {
  description = "Public IP of the web server"
  value       = module.ec2.public_instance_ip
}

output "security_group_id" {
  value = module.subnet.security_group_id
}
