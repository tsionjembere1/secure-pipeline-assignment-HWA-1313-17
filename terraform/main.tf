variable "subnet_id" {
  description = "Approved private subnet ID"
  type        = string
}

variable "ami_id" {
  description = "Approved instance AMI ID"
  type        = string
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
}

resource "aws_instance" "secure" {
  ami                    = var.ami_id
  instance_type          = "t3.micro"
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.secure.id]

  metadata_options {
    http_tokens = "required"
  }
}
