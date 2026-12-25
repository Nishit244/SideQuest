# SideQuest — integrated backend package

## Implemented
- Account registration and login: `/auth` and `/auth?mode=register`.
- Logout: `POST /logout`.
- Passwords stored as salted PBKDF2WithHmacSHA256 hashes (not plaintext).
- Session-backed identity used by the home feed and profile pages.
- Quest creation, claims, proof drops, and live-status updates use the authenticated profile and reject unauthenticated write requests.
- Login/register links and logout action added to the navigation.
- Existing quest, claim, proof, profile, and flash-drop features are retained.

## Technology
Java 8 source/target, Maven WAR, Servlet 3.1, JSP 2.3/JSTL 1.2, intended for Tomcat 8.5 or 9.

## Build and deploy
From this project directory, run:

```sh
mvn clean package
```

Deploy `target/SideQuest.war` to Tomcat. The build was source-checked here by compiling all Java source files with `javac` against the Servlet 3.1 API. A Maven WAR build could not be run in the preparation environment because Maven is not installed.

## Manual smoke test after deployment
1. Open `/auth?mode=register` and create an account.
2. Confirm you are redirected to `/home` and your profile handle appears.
3. Log out, then log in using the email or handle and password.
4. Try creating a quest and claiming a quest while logged in.
5. Log out and verify write actions require login.

## Important limitations
- This version uses the project's existing in-memory `SideQuestStore`. Accounts and app data reset when Tomcat restarts. **No database is configured.**
- Seeded demo profiles do not have passwords; create a new account to test authentication.
- This is a development/college-project backend, not production-ready. Add a persistent database, CSRF protection, HTTPS, login throttling, email verification, and comprehensive ownership/authorization checks before public deployment.
- The skill-demo toggle remains a demonstration endpoint and should be restricted or removed for a public deployment.
