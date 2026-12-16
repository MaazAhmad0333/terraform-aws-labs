data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "app_a" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.app_a.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.lab4_ec2.name

  metadata_options {
    http_tokens = "required" # Enforce IMDSv2
  }

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y amazon-efs-utils python3-boto3
    mkdir -p /mnt/shared
  EOF

  tags = {
    Name   = "bootcamp-lab4-app-a"
    Backup = "daily"
  }
}

resource "aws_instance" "app_b" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.app_b.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.lab4_ec2.name

  metadata_options {
    http_tokens = "required" # Enforce IMDSv2
  }

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y amazon-efs-utils python3-boto3
    mkdir -p /mnt/shared
  EOF

  tags = {
    Name = "bootcamp-lab4-app-b"
  }
}

output "app_a_instance_id" {
  value = aws_instance.app_a.id
}

output "app_b_instance_id" {
  value = aws_instance.app_b.id
}