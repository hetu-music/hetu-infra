variable "region" {
  description = "The AWS region to deploy the ACM certificate into"
  type        = string
}

variable "name" {
  description = "Short name prefix used to tag this certificate"
  type        = string
  default     = "hetu-infra"
}

variable "domain_name" {
  description = "Primary domain for the cert. Wildcards (e.g. *.hetu-music.com) are fine."
  type        = string
}

variable "subject_alternative_names" {
  description = "Additional domains this cert should also cover, if any."
  type        = list(string)
  default     = []
}

variable "key_algorithm" {
  description = "Key algorithm for the ACM certificate (e.g. EC_secp384r1, EC_prime256v1, RSA_2048)"
  type        = string
  default     = "EC_secp384r1"
  nullable    = false

  validation {
    condition = contains([
      "RSA_1024",
      "RSA_2048",
      "RSA_3072",
      "RSA_4096",
      "EC_prime256v1",
      "EC_secp384r1",
      "EC_secp521r1",
    ], var.key_algorithm)
    error_message = "key_algorithm must be a valid AWS ACM key algorithm (e.g. EC_prime256v1, EC_secp384r1, RSA_2048)."
  }
}

variable "zone_id" {
  description = "Cloudflare Zone ID for DNS validation records"
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource this module creates"
  type        = map(string)
  default     = {}
}
