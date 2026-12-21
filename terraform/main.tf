resource "aws_security_group" "secure" {
  name        = "secure-group"
  description = "Restricted SSH access for approved private network"

  ingress {
    description = "SSH access from approved private network"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/24"]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
