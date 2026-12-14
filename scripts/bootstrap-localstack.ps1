param(
    [string]$ContainerName = "localstack"
)

$ErrorActionPreference = "Stop"

$bucketName = "parking-lab-assets-local"

$null = & docker inspect $ContainerName 2>$null
if ($LASTEXITCODE -ne 0) {
    throw "LocalStack container '$ContainerName' is not running. Start it with the README instructions first or pass its name with -ContainerName."
}

$bucketListJson = & docker exec `
    -e AWS_ACCESS_KEY_ID=test `
    -e AWS_SECRET_ACCESS_KEY=test `
    $ContainerName `
    aws --endpoint-url=http://localhost:4566 --region=us-east-1 s3api list-buckets --output json
if ($LASTEXITCODE -ne 0) {
    throw "Failed to list LocalStack S3 buckets. Check that the LocalStack S3 service is enabled."
}

$bucketList = ($bucketListJson -join [Environment]::NewLine) | ConvertFrom-Json
if ($bucketList.Buckets.Name -contains $bucketName) {
    Write-Host "LocalStack S3 bucket '$bucketName' already exists."
    return
}

& docker exec `
    -e AWS_ACCESS_KEY_ID=test `
    -e AWS_SECRET_ACCESS_KEY=test `
    $ContainerName `
    aws --endpoint-url=http://localhost:4566 --region=us-east-1 s3api create-bucket --bucket $bucketName
if ($LASTEXITCODE -ne 0) {
    throw "Failed to create LocalStack S3 bucket '$bucketName'. Check that LocalStack is running with S3 enabled."
}

Write-Host "Created LocalStack S3 bucket '$bucketName'."
