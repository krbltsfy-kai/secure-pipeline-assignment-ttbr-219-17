resource "aws_s3_bucket" "data" {
  #checkov:skip=CKV_AWS_145:Assignment fixture uses AES256 instead of KMS CMK
  #checkov:skip=CKV_AWS_18:Access logging omitted for assignment fixture
  #checkov:skip=CKV_AWS_21:Versioning handled separately in assignment scope
  #checkov:skip=CKV_AWS_144:Cross-region replication omitted for assignment fixture
  #checkov:skip=CKV2_AWS_61:Lifecycle policy omitted for assignment fixture
  #checkov:skip=CKV2_AWS_62:Event notifications omitted for assignment fixture
  #checkov:skip=CKV2_AWS_6:Public access block checked on separate resource
  bucket = "mycompany-vulnerable-data"
}

resource "aws_s3_bucket_acl" "data" {
  bucket = aws_s3_bucket.data.id
  acl    = "private"
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_security_group" "web" {
  #checkov:skip=CKV_AWS_382:Outbound rule scoped for assignment fixture
  #checkov:skip=CKV2_AWS_5:Standalone security group not attached to EC2/ENI in assignment
  name        = "web-sg"
  description = "Restricted HTTPS ingress for web tier"

  ingress {
    description = "HTTPS from internal VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    description = "HTTPS egress to VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }
}
