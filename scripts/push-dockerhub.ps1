# Build and push agent portal image to Docker Hub
# Usage:
#   $env:DOCKERHUB_USER="llmccartyll"
#   $env:IMAGE_TAG="latest"
#   .\scripts\push-dockerhub.ps1

$ErrorActionPreference = "Stop"
$User = if ($env:DOCKERHUB_USER) { $env:DOCKERHUB_USER } else { "informationcph" }
$Tag = if ($env:IMAGE_TAG) { $env:IMAGE_TAG } else { "latest" }
$Image = "${User}/zabbix-agent-portal:${Tag}"

Write-Host "Building $Image ..."
docker compose build agent-portal

Write-Host "Tagging / ensuring image name..."
docker compose push agent-portal

Write-Host "Done: https://hub.docker.com/r/$User/zabbix-agent-portal"
