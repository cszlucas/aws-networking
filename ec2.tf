resource "aws_instance" "public_instance" {
  ami           = "ami-020cba7c55df1f615"
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.public_subnet.id

  tags = {
    Name = "public_instance"
  }
  security_groups = [aws_security_group.web_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y python3

              # Create a simple HTML file
              echo "Hello from public EC2!" > index.html

              # Use Python to serve it on port 80
              # cd /home/ec2-user
              # nohup python3 -m http.server 80 > server.log 2>&1 &
              EOF


}

output "ec2-public-ip" {
  value = aws_instance.public_instance.public_ip
}

#Associate static ipv4 elastic IP address with my ec2 instance. Doesn't change with reboot.
# resource "aws_eip" "eip" {
#   instance = aws_instance.public_instance.id
#   domain   = "vpc"
# }

resource "aws_security_group" "web_sg" {
  name        = "security-group-networking"
  description = "Allow HTTP and SSH"
  vpc_id      = aws_vpc.vpc.id
  ingress { # allows inbound ssh traffic from anywhere. So we can connect to ec2.
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress { # allows inbound http traffic from anywhere. So we can curl to the server.
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress { #allow ping
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress { # allow all outbound traffic. EC2 will need this to reach out to the internet later (e.g., installing packages, calling Lambda).
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "security-group-networking"
  }

}
