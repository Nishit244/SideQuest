package com.sidequest.service;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

/**
 * Bootstraps the in-memory SideQuestStore when the web application starts on Tomcat.
 */
@WebListener
public class SideQuestContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        SideQuestStore store = new SideQuestStore();
        sce.getServletContext().setAttribute(SideQuestStore.CONTEXT_ATTR, store);
        sce.getServletContext().setAttribute(AuthService.CONTEXT_ATTR, new AuthService());
        System.out.println("[SideQuest] In-memory store initialized with "
                + store.getAllProfiles().size() + " profiles, "
                + store.getFlashDrops().size() + " flash drops, and "
                + store.getQuests("all").size() + " quests.");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        sce.getServletContext().removeAttribute(SideQuestStore.CONTEXT_ATTR);
    }
}
