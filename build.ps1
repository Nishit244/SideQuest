param(
    [string]$TomcatHome = "C:\xampp\tomcat",
    [switch]$Deploy
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$SrcJava = Join-Path $ProjectRoot "src\main\java"
$WebApp = Join-Path $ProjectRoot "src\main\webapp"
$OutClasses = Join-Path $ProjectRoot "build\classes"
$ServletApiJar = Join-Path $TomcatHome "lib\servlet-api.jar"
$WarDir = Join-Path $ProjectRoot "build\SideQuest"

if (-not (Test-Path $ServletApiJar)) {
    throw "Could not find servlet-api.jar at $ServletApiJar. Pass -TomcatHome <path-to-tomcat>."
}

Write-Host "1) Cleaning build output..." -ForegroundColor Cyan
if (Test-Path (Join-Path $ProjectRoot "build")) {
    Remove-Item (Join-Path $ProjectRoot "build") -Recurse -Force
}
New-Item -ItemType Directory -Path $OutClasses -Force | Out-Null

$WebAppLib = Join-Path $WebApp "WEB-INF\lib"
$CompileClasspath = $ServletApiJar
if (Test-Path $WebAppLib) {
    $ExtraJars = Get-ChildItem -Path $WebAppLib -Filter "*.jar" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
    if ($ExtraJars) {
        $CompileClasspath = (@($ServletApiJar) + $ExtraJars) -join ";"
    }
}

Write-Host "2) Compiling Java sources (--release 8 for Tomcat 8.5/9.x)..." -ForegroundColor Cyan
$JavaFiles = Get-ChildItem -Path $SrcJava -Recurse -Filter "*.java" | Select-Object -ExpandProperty FullName
& javac --release 8 -encoding UTF-8 -cp $CompileClasspath -d $OutClasses $JavaFiles
if ($LASTEXITCODE -ne 0) {
    throw "javac failed with exit code $LASTEXITCODE"
}

Write-Host "3) Staging exploded WAR at $WarDir..." -ForegroundColor Cyan
New-Item -ItemType Directory -Path $WarDir -Force | Out-Null
Copy-Item "$WebApp\*" $WarDir -Recurse -Force
New-Item -ItemType Directory -Path (Join-Path $WarDir "WEB-INF\classes") -Force | Out-Null
Copy-Item "$OutClasses\*" (Join-Path $WarDir "WEB-INF\classes") -Recurse -Force

# Ensure JSTL 1.2 and MySQL Connector/J jars are present for Tomcat 8.5/9.x
$LibDir = Join-Path $WarDir "WEB-INF\lib"
$JstlJar = Join-Path $LibDir "jstl-1.2.jar"
if (-not (Test-Path $JstlJar)) {
    New-Item -ItemType Directory -Path $LibDir -Force | Out-Null
    Write-Host "Note: jstl-1.2.jar is not yet in src\main\webapp\WEB-INF\lib\. Put jstl-1.2.jar there or run 'mvn package'." -ForegroundColor Yellow
}
$MysqlJar = Get-ChildItem -Path $LibDir -Filter "mysql-connector-j-*.jar" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $MysqlJar) {
    Write-Host "Note: mysql-connector-j-8.0.33.jar is not yet in src\main\webapp\WEB-INF\lib\. Download it and place it there (or run 'mvn package') before connecting to MySQL." -ForegroundColor Yellow
}

if ($Deploy) {
    $Target = Join-Path $TomcatHome "webapps\SideQuest"
    if (-not (Test-Path $Target)) { New-Item -ItemType Directory -Path $Target -Force | Out-Null }
    $TargetClasses = Join-Path $Target "WEB-INF\classes"
    if (Test-Path $TargetClasses) { Remove-Item $TargetClasses -Recurse -Force -ErrorAction SilentlyContinue }
    # Overlay staged files without deleting locked WEB-INF\lib\jstl-1.2.jar while Tomcat is running
    Get-ChildItem -Path $WarDir -Force | ForEach-Object {
        if ($_.Name -eq "WEB-INF") {
            $DestWebInf = Join-Path $Target "WEB-INF"
            if (-not (Test-Path $DestWebInf)) { New-Item -ItemType Directory -Path $DestWebInf -Force | Out-Null }
            Get-ChildItem -Path $_.FullName -Force | ForEach-Object {
                if ($_.Name -eq "lib") {
                    $DestLib = Join-Path $DestWebInf "lib"
                    if (-not (Test-Path $DestLib)) { New-Item -ItemType Directory -Path $DestLib -Force | Out-Null }
                    Get-ChildItem -Path $_.FullName -Force | ForEach-Object {
                        $DestJar = Join-Path $DestLib $_.Name
                        if (-not (Test-Path $DestJar)) {
                            Copy-Item $_.FullName $DestJar -Force
                        }
                    }
                } else {
                    Copy-Item $_.FullName $DestWebInf -Recurse -Force
                }
            }
        } else {
            Copy-Item $_.FullName $Target -Recurse -Force
        }
    }
    Write-Host "4) Deployed to $Target" -ForegroundColor Green
    Write-Host "   Start Tomcat and open: http://localhost:8080/SideQuest/home" -ForegroundColor Green
} else {
    Write-Host "Done! Compiled and staged at $WarDir" -ForegroundColor Green
    Write-Host "To deploy to Tomcat, run: .\build.ps1 -Deploy" -ForegroundColor Green
}
