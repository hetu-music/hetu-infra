include "root" {
  path = find_in_parent_folders("root.hcl")
}

exclude {
  if      = true
  actions = ["all"]
}

dependency "network" {
  config_path = "../network"

  mock_outputs = {
    vpc_id                = "vpc-mock"
    public_subnet_ids     = ["subnet-mock1", "subnet-mock2"]
    alb_security_group_id = "sg-mock"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

terraform {
  source = "../../../modules//aws/alb"
}

inputs = {
  region            = "ap-northeast-1"
  name              = "hetu-infra"
  vpc_id            = dependency.network.outputs.vpc_id
  public_subnet_ids = dependency.network.outputs.public_subnet_ids
  security_group_id = dependency.network.outputs.alb_security_group_id

  certificate = {
    name          = "hetu-infra-demo"
    domain_name   = "aws.hetu-music.com"
    key_algorithm = "EC_secp384r1"
    zone_id       = get_env("CLOUDFLARE_ZONE_ID", "")
  }

  tags = {
    Project     = "hetu-infra"
    Environment = "demo"
    ManagedBy   = "hetu-infra"
  }
}
