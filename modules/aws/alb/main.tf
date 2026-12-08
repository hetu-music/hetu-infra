module "acm" {
  source = "../acm"
  count  = var.certificate != null ? 1 : 0

  region                    = var.region
  name                      = coalesce(var.certificate.name, var.name)
  domain_name               = var.certificate.domain_name
  subject_alternative_names = var.certificate.subject_alternative_names
  key_algorithm             = var.certificate.key_algorithm
  zone_id                   = var.certificate.zone_id
  tags                      = merge(var.tags, var.certificate.tags)
}

resource "aws_lb" "this" {
  region             = var.region
  name               = "${var.name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.security_group_id]
  subnets            = var.public_subnet_ids

  tags = merge(var.tags, { Name = "${var.name}-alb" })
}

resource "aws_lb_target_group" "app" {
  region      = var.region
  name        = "${var.name}-app"
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    path                = var.health_check_path
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 15
    timeout             = 5
    matcher             = "200-399"
  }

  tags = merge(var.tags, { Name = "${var.name}-app" })
}

# Target group attachment is handled by aws/compute.
# HTTP listener: forwards to app if no cert, redirects to HTTPS if cert provided.
resource "aws_lb_listener" "http" {
  region            = var.region
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  dynamic "default_action" {
    for_each = var.certificate == null ? [1] : []
    content {
      type             = "forward"
      target_group_arn = aws_lb_target_group.app.arn
    }
  }

  dynamic "default_action" {
    for_each = var.certificate != null ? [1] : []
    content {
      type = "redirect"
      redirect {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }
}

resource "aws_lb_listener" "https" {
  count = var.certificate != null ? 1 : 0

  region            = var.region
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = module.acm[0].certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
