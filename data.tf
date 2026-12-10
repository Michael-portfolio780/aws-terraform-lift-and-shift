# ---------------------------------------------------------------------------
# Ubuntu 24.04 LTS (Noble Numbat) — latest AMI, resolved dynamically
# Uses Canonical's official SSM parameter path so the ID stays current
# across regions without hardcoding.
# ---------------------------------------------------------------------------
data "aws_ssm_parameter" "ubuntu_2404_ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}
