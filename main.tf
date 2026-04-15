provider "aws" {
  region = "us-east-1"
}

# ✅ Default VPC
data "aws_vpc" "default" {
  default = true
}

# ✅ Subnets
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# ✅ Existing Security Group
data "aws_security_group" "existing_sg" {
  id = "sg-0564af893790f44b9"   # 🔴 Replace
}

# ✅ EC2 Instance
resource "aws_instance" "tomcat_ec2" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2
  instance_type = "t2.micro"

  key_name = "sample-keypair"   # 🔴 Replace

  subnet_id = data.aws_subnets.default.ids[0]

  vpc_security_group_ids = [data.aws_security_group.existing_sg.id]

  associate_public_ip_address = true

  user_data = <<-EOF
              #!/bin/bash

              # Update system
              yum update -y

              # Install Java
              yum install java-1.8.0-openjdk -y

              # Set JAVA_HOME automatically
              JAVA_PATH=$(readlink -f $(which java))
              JAVA_HOME=$(echo $JAVA_PATH | sed 's:/bin/java::')

              echo "export JAVA_HOME=$JAVA_HOME" >> /etc/profile
              echo "export PATH=$JAVA_HOME/bin:$PATH" >> /etc/profile

              source /etc/profile

              # Install Tomcat
              cd /opt
              wget https://archive.apache.org/dist/tomcat/tomcat-9/v9.0.65/bin/apache-tomcat-9.0.65.tar.gz
              tar -xvzf apache-tomcat-9.0.65.tar.gz
              mv apache-tomcat-9.0.65 tomcat

              # Permissions
              chmod +x /opt/tomcat/bin/*.sh

              # Start Tomcat with JAVA_HOME
              export JAVA_HOME=$JAVA_HOME
              /opt/tomcat/bin/startup.sh

              # Deploy App
              mkdir -p /opt/tomcat/webapps/myapp
              cat <<EOT > /opt/tomcat/webapps/myapp/index.jsp
              <html>
              <body>
              <h1>Hello Ravi! 🚀 Fully Automated Terraform Deployment</h1>
              </body>
              </html>
              EOT

              EOF

  tags = {
    Name = "Tomcat-Terraform"
  }
}