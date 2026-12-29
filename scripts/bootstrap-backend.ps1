param(
  [Parameter(Mandatory = $true)]
  [string]$BucketName,

  [Parameter(Mandatory = $true)]
  [string]$DynamoTableName,

  [Parameter(Mandatory = $false)]
  [string]$Region = "ap-southeast-1"
)

$ErrorActionPreference = "Stop"

# us-east-1 does not accept LocationConstraint in AWS S3 CreateBucket API
if ($Region -eq "us-east-1") {
  aws s3api create-bucket --bucket $BucketName --region $Region
} else {
  aws s3api create-bucket `
    --bucket $BucketName `
    --region $Region `
    --create-bucket-configuration LocationConstraint=$Region
}

aws s3api put-bucket-versioning `
  --bucket $BucketName `
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption `
  --bucket $BucketName `
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

aws s3api put-public-access-block `
  --bucket $BucketName `
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws dynamodb create-table `
  --table-name $DynamoTableName `
  --attribute-definitions AttributeName=LockID,AttributeType=S `
  --key-schema AttributeName=LockID,KeyType=HASH `
  --billing-mode PAY_PER_REQUEST `
  --region $Region
