output "dns_name" {
  description = "Point Cloudflare's apex CNAME here once the DNS handoff happens"
  value       = aws_lb.this.dns_name
}

output "zone_id" {
  value = aws_lb.this.zone_id
}

output "arn" {
  value = aws_lb.this.arn
}

output "target_group_arn" {
  value = aws_lb_target_group.app.arn
}

output "certificate_arn" {
  description = "Validated ACM certificate ARN managed by this module, or null if HTTPS is disabled"
  value       = try(module.acm[0].certificate_arn, null)
}
