data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lab4_ec2" {
  name               = "bootcamp-${var.student_name}-lab4-ec2"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.lab4_ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "s3_uploads" {
  name = "s3-put-uploads"
  role = aws_iam_role.lab4_ec2.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject"]
      Resource = "${aws_s3_bucket.assets.arn}/uploads/*"
    }]
  })
}

resource "aws_iam_instance_profile" "lab4_ec2" {
  name = "bootcamp-${var.student_name}-lab4-ec2"
  role = aws_iam_role.lab4_ec2.name
}