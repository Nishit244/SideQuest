package com.sidequest.servlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * Toggles the demo "Test Without Skill" switch in session so reviewers can test
 * both paths of SkillVerifiedClaimStrategy during a presentation.
 */
@WebServlet("/toggle-skill-demo")
public class ToggleSkillDemoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json;charset=UTF-8");
        HttpSession session = req.getSession(true);

        boolean current = Boolean.TRUE.equals(session.getAttribute("testWithoutSkill"));
        String explicit = req.getParameter("enabled");
        boolean next = explicit != null ? Boolean.parseBoolean(explicit) : !current;
        session.setAttribute("testWithoutSkill", next);

        PrintWriter out = resp.getWriter();
        out.write("{\"success\":true,\"testWithoutSkill\":" + next + "}");
    }
}
