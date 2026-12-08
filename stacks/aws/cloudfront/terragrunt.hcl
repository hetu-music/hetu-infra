include "root" {
  path = find_in_parent_folders("root.hcl")
}

# CloudFront distributions for pre.hetu-music.com and www.hetu-music.com.
# us-east-1 wildcard ACM certificate is managed in the same state via modules/aws/acm;
# app-facing CNAME is in stacks/cloudflare/dns.

dependency "security_guard_function" {
  config_path = "../cloudfront-function/security-guard"

  mock_outputs = {
    arn = "arn:aws:cloudfront::000000000000:function/mock-security-guard"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

terraform {
  source = "../../../modules//aws/cloudfront"
}

inputs = {
  name = "hetu-infra"

  tags = {
    Project     = "hetu-infra"
    Environment = "production"
    ManagedBy   = "hetu-infra"
  }

  certificates = {
    "wildcard" = {
      name                      = "hetu-infra-wildcard"
      domain_name               = "hetu-music.com"
      subject_alternative_names = ["*.hetu-music.com"]
      key_algorithm             = "EC_secp384r1"
      zone_id                   = get_env("CLOUDFLARE_ZONE_ID", "")
    }
  }

  distributions = {
    "pre" = {
      comment                  = "CloudFront for pre.hetu-music.com"
      aliases                  = ["pre.hetu-music.com"]
      origin_id                = "hetu-infra-pre"
      origin_domain_name       = get_env("PRE_ORIGIN_DOMAIN_NAME", "")
      certificate_key          = "wildcard"
      minimum_protocol_version = "TLSv1.2_2025"
      cache_policy_id          = "CachingDisabled"
      origin_request_policy_id = "AllViewerExceptHostHeader"
    }
    "www" = {
      comment                  = "CloudFront for www.hetu-music.com"
      aliases                  = ["www.hetu-music.com"]
      origin_id                = "hetu-infra-www"
      origin_domain_name       = get_env("WWW_ORIGIN_DOMAIN_NAME", "")
      certificate_key          = "wildcard"
      minimum_protocol_version = "TLSv1.2_2025"
      cache_policy_id          = "UseOriginCacheControlHeaders-QueryStrings" # Only caches when origin sends Cache-Control; includes query strings in cache key
      origin_request_policy_id = "AllViewer"
      geo_restriction = {
        restriction_type = "whitelist"
        locations        = ["CN", "HK", "MO"]
      }
      function_associations = [
        {
          event_type   = "viewer-request"
          function_arn = dependency.security_guard_function.outputs.arn
        }
      ]
    }
  }
}

