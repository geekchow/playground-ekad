# Create VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "minikube-vpc"
  }
}

# Create Internet Gateway
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "minikube-igw"
  }
}

# Create Route Table
resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "minikube-rt"
  }
}

# Create Subnet
resource "aws_subnet" "main" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-east-1a"  # Change to your preferred AZ
  map_public_ip_on_launch = true

  tags = {
    Name = "minikube-subnet"
  }
}

# Associate Route Table with Subnet
resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.main.id
  route_table_id = aws_route_table.main.id
}

# Create Security Group
resource "aws_security_group" "minikube_sg" {
  name        = "minikube-security-group"
  description = "Security group for Minikube EC2 instance"
  vpc_id      = aws_vpc.main.id

  # SSH access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP access
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS access
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Minikube service ports
  ingress {
    from_port   = 30000
    to_port     = 32767
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "minikube-sg"
  }
}

# Create EC2 Instance
resource "aws_instance" "minikube_server" {
  ami           = var.is_baking  ? data.aws_ami.ubuntu.id : data.aws_ami.ckad_exam.id 
  instance_type = var.instance_type
  key_name      = var.key_name

  subnet_id              = aws_subnet.main.id
  vpc_security_group_ids = [aws_security_group.minikube_sg.id]

  connection {
    type        = "ssh"
    user        = "ubuntu"  # The default user for Ubuntu AMIs
    private_key = file("~/.ssh/${var.key_name}.pem")  # Path to your private key
    host        = self.public_ip  # The public IP of the newly created instance
  }

  # This provisioner uploads the shell script to the EC2 instance
  provisioner "file" {
    source      = "install_minikube.sh"  # Local path to your script
    destination = "/home/ubuntu/install_minikube.sh"  # Remote path on the EC2 instance
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /home/ubuntu/install_minikube.sh",
      # The script can be run later manually, or you can uncomment the next line to execute it immediately:
      # "sudo /home/ubuntu/install_minikube.sh"
    ]
  }


  # Use unlimited CPU credits for consistent performance [10](@ref)
  credit_specification {
    cpu_credits = "unlimited"
  }

  # user_data = filebase64("${path.module}/user_data.sh")

  root_block_device {
    volume_size = 20
    volume_type = "gp2"
  }

  tags = {
    Name = "minikube-ec2-instance"
  }
}
