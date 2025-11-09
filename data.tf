data "aws_ami" "ubuntu" {
  most_recent = true # 确保获取最新的一个
  owners      = ["099720109477"] # 这是 Canonical 官方的 AWS 账户 ID，必须指定

  filter {
    name   = "name"
    # 使用通配符匹配 Ubuntu 22.04 LTS 的 AMI 名称模式
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"] # 确保是 x86 架构
  }
}

data "aws_ami" "ckad_exam" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ckad-exam"]
  }

  owners = ["self"] # limit to AMIs owned by your account
}