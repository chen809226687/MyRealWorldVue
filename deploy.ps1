# =====================================================
# deploy.ps1
# 一键部署 Vue 前端到 Linux 服务器
# =====================================================


# =====================================================
# Step 0: 配置区
# =====================================================

# Linux 服务器信息
$server = "111.229.145.58"          # 服务器 IP
$user = "ubuntu"                   # SSH 用户名
$password = "chen992211.."          # SSH 密码（仅测试使用，不安全）

# 服务器上网站目录
$remotePath = "/var/www/html/realworld"

# 本地 dist 目录（自动基于脚本所在路径）
$localPath = Join-Path $PSScriptRoot "dist"

# 是否重启 nginx
$restartNginx = $true
$nginxRestartCmd = "sudo systemctl restart nginx"


# =====================================================
# Step 1: 构建 Vue 项目
# =====================================================

Write-Host "Step 1: Building Vue project..." -ForegroundColor Cyan

# 安装依赖（可重复执行）
npm install

# 构建生产环境文件
npm run build

# 校验 dist 是否存在
if (!(Test-Path $localPath)) {
    Write-Error "Build failed: dist folder not found"
    exit 1
}

Write-Host "Build success: dist folder generated" -ForegroundColor Green


# =====================================================
# Step 2: 准备服务器临时目录
# =====================================================

Write-Host "Step 2: Preparing temporary directory on server..." -ForegroundColor Cyan

# 在服务器上创建临时目录（无需 sudo）
plink -batch -pw $password $user@$server "mkdir -p /tmp/realworld"

if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to create temporary directory on server"
    exit 1
}

Write-Host "Temporary directory is ready" -ForegroundColor Green


# =====================================================
# Step 3: 上传 dist 文件到服务器
# =====================================================

Write-Host "Step 3: Uploading dist files to server..." -ForegroundColor Cyan

# 上传 dist 下所有文件到服务器临时目录
pscp -pw $password -r "$localPath\*" `
      "${user}@${server}:/tmp/realworld"

if ($LASTEXITCODE -ne 0) {
    Write-Error "File upload failed"
    exit 1
}

Write-Host "Files uploaded successfully" -ForegroundColor Green


# =====================================================
# Step 4: 部署到 Nginx 网站目录（使用 sudo）
# =====================================================


Write-Host "Step 4: Deploying files to web directory..." -ForegroundColor Cyan

# 1. Ensure web directory exists
plink -batch -pw $password $user@$server "sudo mkdir -p $remotePath"
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to create web directory"
    exit 1
}

# 2. Clear old files
plink -batch -pw $password $user@$server "sudo rm -rf $remotePath/*"
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to clean web directory"
    exit 1
}

# 3. Copy new files
plink -batch -pw $password $user@$server "sudo cp -r /tmp/realworld/* $remotePath"
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to copy files to web directory"
    exit 1
}

# 4. Fix permissions
plink -batch -pw $password $user@$server "sudo chown -R www-data:www-data $remotePath"
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to set ownership for web directory"
    exit 1
}

Write-Host "Web files deployed successfully" -ForegroundColor Green

# =====================================================
# Step 5: 重启 Nginx（可选）
# =====================================================

if ($restartNginx) {
    Write-Host "Step 5: Restarting Nginx service..." -ForegroundColor Cyan
    plink -batch -pw $password $user@$server "$nginxRestartCmd"
    Write-Host "Nginx restarted successfully" -ForegroundColor Green
}


# =====================================================
# 完成
# =====================================================

Write-Host "Deployment completed successfully!" -ForegroundColor Green
