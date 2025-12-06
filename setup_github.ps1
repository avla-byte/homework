# Скрипт настройки подключения к GitHub
param(
    [Parameter(Mandatory=$true)]
    [string]$GitHubToken,
    
    [Parameter(Mandatory=$false)]
    [string]$RepoUrl = "",
    
    [Parameter(Mandatory=$false)]
    [string]$RepoName = "homework"
)

# Добавляем Git в PATH
$env:Path += ";C:\Program Files\Git\bin"

Write-Host "Настройка подключения к GitHub..." -ForegroundColor Green

# Если URL не указан, определяем имя пользователя через GitHub API
if ($RepoUrl -eq "") {
    Write-Host "Определение имени пользователя через GitHub API..." -ForegroundColor Yellow
    try {
        $headers = @{
            "Authorization" = "token $GitHubToken"
            "Accept" = "application/vnd.github.v3+json"
        }
        $userResponse = Invoke-RestMethod -Uri "https://api.github.com/user" -Headers $headers -Method Get
        $GitHubUsername = $userResponse.login
        Write-Host "Найден пользователь: $GitHubUsername" -ForegroundColor Green
        $RepoUrl = "https://github.com/$GitHubUsername/$RepoName.git"
    } catch {
        Write-Host "Ошибка при определении имени пользователя: $_" -ForegroundColor Red
        Write-Host "Пожалуйста, укажите полный URL репозитория вручную" -ForegroundColor Yellow
        exit 1
    }
}

# Настраиваем remote с токеном
$RepoUrlWithToken = $RepoUrl -replace 'https://', "https://$GitHubToken@"

# Проверяем, есть ли уже remote
$existingRemote = git remote get-url origin 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "Обновление существующего remote 'origin'..." -ForegroundColor Yellow
    git remote set-url origin $RepoUrlWithToken
} else {
    Write-Host "Добавление remote 'origin'..." -ForegroundColor Yellow
    git remote add origin $RepoUrlWithToken
}

# Настраиваем credential helper для сохранения токена
git config --global credential.helper store

# Сохраняем токен в credential store
$credentialLine = "https://$GitHubToken@github.com"
$gitCredentialPath = "$env:USERPROFILE\.git-credentials"
Add-Content -Path $gitCredentialPath -Value $credentialLine -Force

Write-Host "Проверка подключения..." -ForegroundColor Green
git remote -v

Write-Host "`nПодключение к GitHub настроено успешно!" -ForegroundColor Green
Write-Host "Remote URL: $($RepoUrl -replace 'https://.*@', 'https://***@')" -ForegroundColor Cyan

