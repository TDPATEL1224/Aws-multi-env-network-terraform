output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "bastion_sg_id" {
  value = module.bastion_sg.sg_id
}

output "vm1_private_ip" {
  value = aws_instance.webserver["vm1"].private_ip
}

output "vm2_private_ip" {
  value = aws_instance.webserver["vm2"].private_ip
}
