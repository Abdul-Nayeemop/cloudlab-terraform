# ---------- Role that EC2 instances can use ----------
resource "aws_iam_role" "web" {
  name        = "${var.project_name}-ec2-role"
  description = "Web servers: read the DB secret, send CloudWatch logs and metrics"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# ---------- Permission: read ONLY the Terraform DB secret ----------
resource "aws_iam_role_policy" "read_db_secret" {
  name = "read-db-secret"
  role = aws_iam_role.web.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ReadDbSecret"
      Effect   = "Allow"
      Action   = "secretsmanager:GetSecretValue"
      Resource = aws_secretsmanager_secret.db.arn
    }]
  })
}

# ---------- Permission: CloudWatch agent (AWS managed policy) ----------
resource "aws_iam_role_policy_attachment" "cw_agent" {
  role       = aws_iam_role.web.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# ---------- Instance profile: the wrapper EC2 actually attaches ----------
resource "aws_iam_instance_profile" "web" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.web.name
}