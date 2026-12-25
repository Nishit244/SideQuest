<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Join SideQuest</title>
<style>
*{box-sizing:border-box}.shell{min-height:100vh;display:grid;place-items:center;padding:24px;background:#0b1020;color:#f8fafc;font-family:Arial,sans-serif}
.card{width:min(460px,100%);padding:34px;border:1px solid #27324b;border-radius:22px;background:#121a2c;box-shadow:0 24px 70px #0006}
h1{margin:0 0 8px;font-size:30px}.muted{color:#9ca9bf}.field{display:block;width:100%;margin:8px 0 16px;padding:13px;border:1px solid #34415b;border-radius:10px;background:#0c1425;color:white}
button{width:100%;padding:14px;border:0;border-radius:10px;background:#6366f1;color:white;font-weight:700;cursor:pointer}.error{padding:12px;border-radius:9px;background:#4b1f2b;color:#fecdd3;margin:14px 0}a{color:#a5b4fc}
</style></head><body><main class="shell"><section class="card">
<h1>Join SideQuest 🚀</h1><p class="muted">Create your student account and start finding campus gigs.</p>
<% if(request.getAttribute("error") != null){ %><div class="error"><c:out value="${error}" /></div><% } %>
<form method="post" action="${pageContext.request.contextPath}/auth">
<input type="hidden" name="action" value="register">
<label>Full name</label><input class="field" name="name" required minlength="2" maxlength="60" autocomplete="name">
<label>Choose a handle</label><input class="field" name="handle" required minlength="3" maxlength="24" pattern="[A-Za-z0-9_.]+" placeholder="e.g. rohit.cs">
<label>Email</label><input class="field" type="email" name="email" required autocomplete="email">
<label>Password (minimum 8 characters)</label><input class="field" type="password" name="password" required minlength="8" maxlength="128" autocomplete="new-password">
<label>Confirm password</label><input class="field" type="password" name="confirmPassword" required minlength="8" maxlength="128" autocomplete="new-password">
<button type="submit">Create Account</button></form>
<p class="muted">Already registered? <a href="${pageContext.request.contextPath}/auth">Log in</a></p>
</section></main></body></html>
