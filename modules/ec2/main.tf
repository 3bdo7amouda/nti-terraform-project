data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"]
}

resource "aws_instance" "pub_ec2" {
  count                       = var.instance_count >= 1 ? 1 : 0
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.pub_subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  associate_public_ip_address = true
  key_name                    = aws_key_pair.deployer.key_name

  tags = {
    Name = "public-instance"
    Type = "Public"
  }

  lifecycle {
    create_before_destroy = true
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y nginx",
      "sudo tee /var/www/html/index.html > /dev/null <<'EOF'",
      "<!DOCTYPE html>",
      "<html>",
      "<head>",
      "    <title>Hello from Terraform</title>",
      "</head>",
      "<body>",
      "    <h1>Hello from Terraform</h1>",
      "</body>",
      "</html>",
      "EOF",

      "sudo systemctl start nginx",
      "sudo systemctl enable nginx",

      "sudo ufw --force enable",
      "sudo ufw allow 22/tcp",
      "sudo ufw allow 80/tcp",
      "sudo ufw allow 443/tcp",

      "echo 'Access your site at: http://${self.public_ip}'"
    ]

    connection {
      type        = "ssh"
      user        = "ubuntu"
      private_key = file("~/.ssh/terraform-key")
      host        = self.public_ip
      timeout     = "10m"
    }
  }

  provisioner "local-exec" {
    command = "echo 'Public instance ${self.id} created with IP ${self.public_ip}' >> terraform-instances.log"
  }

  provisioner "local-exec" {
    command = "echo 'Web server available at: http://${self.public_ip}'"
  }
}

resource "aws_instance" "pri_ec2" {
  count                       = var.instance_count >= 1 ? 1 : 0
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.pri_subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  associate_public_ip_address = false
  key_name                    = aws_key_pair.deployer.key_name

  tags = {
    Name = "private-instance"
    Type = "Private"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_key_pair" "deployer" {
  key_name   = "terraform-deployer-key"
  public_key = file("~/.ssh/terraform-key.pub")

  tags = {
    Name = "Terraform Deployer Key"
  }
}