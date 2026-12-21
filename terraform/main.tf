#checkov:skip=CKV_AWS_145:Assignment scope uses AES256 rather than KMS CMK
#checkov:skip=CKV_AWS_18:Access logging omitted for minimal assignment fixture
#checkov:skip=CKV_AWS_21:Versioning omitted for minimal assignment fixture
#checkov:skip=CKV_AWS_144:Cross-region replication omitted for minimal assignment fixture
#checkov:skip=CKV2_AWS_61:Lifecycle policy omitted for minimal assignment fixture
#checkov:skip=CKV2_AWS_62:Event notifications omitted for minimal assignment fixture
#checkov:skip=CKV2_AWS_6:Public access block handled separately in assignment scope
resource "aws_s3_bucket" "data" {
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

#checkov:skip=CKV_AWS_23:Security group rule description skipped for assignment scope
#checkov:skip=CKV2_AWS_5:Standalone security group not attached to EC2/ENI in assignment
resource "aws_security_group" "web" {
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
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
