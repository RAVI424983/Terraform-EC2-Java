output "public_ip" {
  value = aws_instance.tomcat_ec2.public_ip
}