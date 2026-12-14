
terraform {
  backend "s3" {
    bucket       = "terraform-state-228820574234-shivam-2026"
    key          = "terraform/part2/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_security_group" "app_sg" {
  name   = "terraform-shivam-separate-sg"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "flask_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    set -eux
    apt-get update -y
    apt-get install -y python3-venv python3-pip
    mkdir -p /opt/flask-app
    cd /opt/flask-app
    python3 -m venv venv
    ./venv/bin/pip install flask gunicorn
    cat > app.py <<'PY'
    from flask import Flask, jsonify
    app = Flask(__name__)
    @app.route("/")
    def home():
        return jsonify(application="Flask Backend", status="Running")
    @app.route("/health")
    def health():
        return jsonify(status="healthy")
    PY
    cat > /etc/systemd/system/flask.service <<'SERVICE'
    [Unit]
    Description=Flask
    After=network.target
    [Service]
    WorkingDirectory=/opt/flask-app
    ExecStart=/opt/flask-app/venv/bin/gunicorn --bind 0.0.0.0:5000 app:app
    Restart=always
    [Install]
    WantedBy=multi-user.target
    SERVICE
    systemctl daemon-reload
    systemctl enable --now flask
  EOF

  tags = {
    Name = "Terraform-Shivam-Flask-EC2"
  }
}

resource "aws_instance" "express_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    set -eux
    apt-get update -y
    apt-get install -y nodejs npm
    mkdir -p /opt/express-app
    cd /opt/express-app
    npm init -y
    npm install express
    cat > server.js <<'JS'
    const express = require('express');
    const app = express();
    app.get('/', (req,res) => res.json({application:'Express Frontend',status:'Running'}));
    app.get('/health', (req,res) => res.json({status:'healthy'}));
    app.listen(3000,'0.0.0.0');
    JS
    cat > /etc/systemd/system/express.service <<'SERVICE'
    [Unit]
    Description=Express
    After=network.target
    [Service]
    WorkingDirectory=/opt/express-app
    ExecStart=/usr/bin/node /opt/express-app/server.js
    Restart=always
    [Install]
    WantedBy=multi-user.target
    SERVICE
    systemctl daemon-reload
    systemctl enable --now express
  EOF

  tags = {
    Name = "Terraform-Shivam-Express-EC2"
  }
}
