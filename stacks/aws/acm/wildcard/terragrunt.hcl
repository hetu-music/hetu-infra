include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Deprecated: wildcard certificate is now managed inside stacks/aws/cloudfront.
# Kept excluded from CI plan/apply only for local `terragrunt destroy` cleanup, then remove this directory.
exclude {
  if      = true
  actions = ["plan", "apply"]
}

terraform {
  source = "../../../../modules/aws/acm"
}

inputs = {
  region                    = "us-east-1"
  name                      = "hetu-infra-wildcard"
  domain_name               = "hetu-music.com"
  subject_alternative_names = ["*.hetu-music.com"]
  zone_id                   = get_env("CLOUDFLARE_ZONE_ID", "")

  tags = {
    Project     = "hetu-infra"
    Environment = "production"
    ManagedBy   = "hetu-infra"
  }
}
