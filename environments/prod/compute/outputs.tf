output "vm1_private_ip" {
  value = aws_instance.vm["vm1"].private_ip
}

output "vm2_private_ip" {
  value = aws_instance.vm["vm2"].private_ip
}
