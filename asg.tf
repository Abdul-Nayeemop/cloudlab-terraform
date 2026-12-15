# ---------- Launch template: how to build each web server ----------
resource "aws_launch_template" "web" {
  name_prefix   = "${var.project_name}-web-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  user_data = base64encode(<<-EOF
    #!/bin/bash
    mkdir -p /etc/systemd/system/cloudlabapi.service.d
    cat > /etc/systemd/system/cloudlabapi.service.d/override.conf <<'CONF'
    [Service]
    Environment=Database__SecretId=${aws_secretsmanager_secret.db.name}
    CONF
    systemctl daemon-reload
    systemctl restart cloudlabapi
  EOF
  )

  vpc_security_group_ids = [aws_security_group.web.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.web.name
  }

  metadata_options {
    http_tokens = "required"
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-web"
    }
  }
}

# ---------- Auto Scaling Group: keeps 2 servers running ----------
resource "aws_autoscaling_group" "web" {
  name             = "${var.project_name}-web-asg"
  min_size         = 2
  max_size         = 3
  desired_capacity = 2

  vpc_zone_identifier = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  target_group_arns   = [aws_lb_target_group.web.arn]

  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"


  }

  depends_on = [aws_secretsmanager_secret_version.db]
}