# Deploying SideQuest with Docker (Railway / Render)

SideQuest packages as a multi-stage Docker image built on `tomcat:8.5-jdk8` and deploys into `/usr/local/tomcat/webapps/ROOT` so the app is served directly at `/` (not `/SideQuest/`).

## Environment Variables

Configure these environment variables in your Railway / Render service settings:

| Variable | Required | Default (Local Windows / XAMPP) | Example (Cloud) |
| --- | --- | --- | --- |
| `DB_URL` | Yes | `jdbc:mysql://localhost:3307/sidequest?useSSL=false&allowPublicKeyRetrieval=true&useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Kolkata` | `jdbc:mysql://<host>:<port>/sidequest?useSSL=true&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata` |
| `DB_USER` | Yes | `root` | `sidequest_user` |
| `DB_PASSWORD` | Yes | *(empty string)* | `<strong-password>` |
| `UPLOAD_DIR` | No | `C:\sidequest_data\uploads\posts` | `/data/uploads/posts` |

> **UTF-8 Safety:** `DbConnection.getUrl()` automatically appends `useUnicode=true` and `characterEncoding=UTF-8` to `DB_URL` if they are not already present.

## Persistent Volume

Mount a persistent volume so uploaded quest cover images and profile post media survive restarts and redeploys:

- **Mount path:** `/data/uploads/posts`
- **Matching env var:** `UPLOAD_DIR=/data/uploads/posts` (already set as the default inside the `Dockerfile`).

## Database Initialization

Run these SQL scripts once against your cloud MySQL 8 database before starting traffic:

1. `sql/schema.sql`
2. `sql/seed.sql` (optional — seeds demo accounts `@aditya.cs` (`PEER`) and `@riya.design` (`LEAD`), plus sample quests, squads, and communities)

## Local Build Verification

Local Windows / XAMPP deployment continues to work unchanged:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1 -Deploy
```

## Docker Build & Run Locally

```bash
docker build -t sidequest .
docker run -p 8080:8080 \
  -e DB_URL="jdbc:mysql://host.docker.internal:3307/sidequest?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata" \
  -e DB_USER="root" \
  -e DB_PASSWORD="your-password" \
  -e UPLOAD_DIR="/data/uploads/posts" \
  -v sidequest_uploads:/data/uploads/posts \
  sidequest
```

Then open `http://localhost:8080/home`.
