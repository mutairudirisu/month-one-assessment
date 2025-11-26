output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "bastion_public_ip" {
  description = "Public IP address of the bastion host"
  value       = aws_eip.bastion.public_ip
}

output "web_server_1_public_ip" {
  description = "Public IP address of web server 1"
  value       = aws_eip.web_1.public_ip
}

output "web_server_2_public_ip" {
  description = "Public IP address of web server 2"
  value       = aws_eip.web_2.public_ip
}

output "web_server_1_private_ip" {
  description = "Private IP address of web server 1"
  value       = aws_instance.web_1.private_ip
}

output "web_server_2_private_ip" {
  description = "Private IP address of web server 2"
  value       = aws_instance.web_2.private_ip
}

output "database_server_private_ip" {
  description = "Private IP address of database server"
  value       = aws_instance.database.private_ip
}

output "web_server_1_url" {
  description = "URL for web server 1"
  value       = "http://${aws_eip.web_1.public_ip}"
}

output "web_server_2_url" {
  description = "URL for web server 2"
  value       = "http://${aws_eip.web_2.public_ip}"
}

output "note" {
  description = "Important note about this deployment"
  value       = "Load Balancer not deployed due to account restrictions. Access web servers directly via their public IPs."
}





# output "vpc_id" {
#   description = "ID of the VPC"
#   value       = aws_vpc.main.id
# }

# output "load_balancer_dns_name" {
#   description = "DNS name of the Application Load Balancer"
#   value       = aws_lb.main.dns_name
# }

# output "bastion_public_ip" {
#   description = "Public IP address of the bastion host"
#   value       = aws_eip.bastion.public_ip
# }

# output "web_server_1_private_ip" {
#   description = "Private IP address of web server 1"
#   value       = aws_instance.web_1.private_ip
# }

# output "web_server_2_private_ip" {
#   description = "Private IP address of web server 2"
#   value       = aws_instance.web_2.private_ip
# }

# output "database_server_private_ip" {
#   description = "Private IP address of database server"
#   value       = aws_instance.database.private_ip
# }