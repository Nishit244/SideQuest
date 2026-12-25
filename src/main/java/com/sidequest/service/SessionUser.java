package com.sidequest.service;

import com.sidequest.model.StudentProfile;
import javax.servlet.http.HttpServletRequest;

/** Resolves the profile associated with the current HTTP session. */
public final class SessionUser {
    private SessionUser() { }
    public static StudentProfile get(HttpServletRequest request, SideQuestStore store) {
        Object handle = request.getSession(false) == null ? null : request.getSession(false).getAttribute("userHandle");
        return handle instanceof String ? store.findProfile((String) handle) : null;
    }
}
