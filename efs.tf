resource "aws_security_group" "app_sg" {
  name        = "bootcamp-lab4-app-sg"
  description = "App tier - zero inbound rules (Session Manager only)"
  vpc_id      = aws_vpc.lab4.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bootcamp-lab4-app-sg"
  }
}

resource "aws_security_group" "efs_sg" {
  name        = "bootcamp-lab4-efs-sg"
  description = "Allow NFS (2049) from app-sg only"
  vpc_id      = aws_vpc.lab4.id

  ingress {
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bootcamp-lab4-efs-sg"
  }
}

resource "aws_efs_file_system" "bootcamp" {
  encrypted = true

  tags = {
    Name   = "bootcamp-efs"
    Backup = "daily" # Used by AWS Backup in Step 6
  }
}

resource "aws_efs_mount_target" "app_a" {
  file_system_id  = aws_efs_file_system.bootcamp.id
  subnet_id       = aws_subnet.app_a.id
  security_groups = [aws_security_group.efs_sg.id]
}

resource "aws_efs_mount_target" "app_b" {
  file_system_id  = aws_efs_file_system.bootcamp.id
  subnet_id       = aws_subnet.app_b.id
  security_groups = [aws_security_group.efs_sg.id]
}

output "efs_id" {
  value = aws_efs_file_system.bootcamp.id
}