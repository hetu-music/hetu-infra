variable "name" {
  description = "Name prefix for CloudFront resources"
  type        = string
  default     = "hetu-infra"
}

variable "tags" {
  description = "Tags applied to all CloudFront distributions"
  type        = map(string)
  default     = {}
}

variable "certificates" {
  description = "Map of us-east-1 ACM certificates managed alongside CloudFront so rotations happen atomically in one state."
  type = map(object({
    name                      = optional(string)
    domain_name               = string
    subject_alternative_names = optional(list(string), [])
    key_algorithm             = optional(string, "EC_prime256v1")
    zone_id                   = string
    tags                      = optional(map(string), {})
  }))
  default = {}
}

variable "distributions" {
  description = "Map of CloudFront distributions to manage."
  type = map(object({
    comment                  = optional(string, "")
    aliases                  = list(string)
    origin_id                = string
    origin_domain_name       = string
    origin_path              = optional(string, "")
    certificate_key          = optional(string, null)
    acm_certificate_arn      = optional(string, null)
    minimum_protocol_version = optional(string, "TLSv1.3_2025")
    grpc_enabled             = optional(bool, false)
    cache_policy_id          = optional(string, null)
    origin_request_policy_id = optional(string, null)
    geo_restriction = optional(object({
      restriction_type = optional(string, "none")
      locations        = optional(list(string), [])
    }), {})
    function_associations = optional(list(object({
      event_type   = string
      function_arn = string
    })), [])
    tags = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for d in values(var.distributions) :
      (d.certificate_key != null) != (d.acm_certificate_arn != null) &&
      (d.certificate_key == null || contains(keys(var.certificates), d.certificate_key))
    ])
    error_message = "Each distribution must set exactly one of certificate_key (present in var.certificates) or acm_certificate_arn."
  }
}
