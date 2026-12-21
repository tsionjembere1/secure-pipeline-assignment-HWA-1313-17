variable "subnet_id" {
  description = "Approved private subnet ID"
  type        = string
}

variable "ami_id" {
  description = "Approved instance AMI ID"
  type        = string
}

resource "aws_iam_role" "ec2_role" {
  name = "secure-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "secure-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_security_group" "secure" {
  name        = "secure-group"
  description = "Restricted SSH access"

  ingress {
    description = "SSH from approved private network"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/24"]
  }

  egress {
    description = "HTTPS outbound only"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "secure" {
  ami                  = var.ami_id
  instance_type        = "t3.micro"
  subnet_id            = var.subnet_id
  ebs_optimized        = true
  monitoring           = true
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  vpc_security_group_ids = [aws_security_group.secure.id]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }
}
