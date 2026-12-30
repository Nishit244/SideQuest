package com.sidequest.service;

import com.sidequest.util.DbConnection;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

/**
 * Bootstraps SideQuestStore and AuthService when the web application starts on Tomcat.
 * Connects to MySQL when reachable; logs a warning and falls back to in-memory seed data if not.
 */
@WebListener
public class SideQuestContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        SideQuestStore store = new SideQuestStore();
        AuthService authService = new AuthService();

        if (DbConnection.testConnection()) {
            boolean loaded = store.loadFromDatabase();
            authService.setDbEnabled(loaded);
            if (loaded) {
                System.out.println("[SideQuest] Connected to MySQL (" + DbConnection.getUrl() + ") and loaded "
                        + store.getAllProfiles().size() + " profiles, "
                        + store.getFlashDrops().size() + " flash drops, and "
                        + store.getQuests("all").size() + " quests.");
            } else {
                System.err.println("[SideQuest] WARNING: MySQL was reachable, but loading tables failed. "
                        + "Make sure sql/schema.sql and sql/seed.sql have been executed. "
                        + "Running with in-memory fallback.");
            }
        } else {
            System.err.println("[SideQuest] WARNING: MySQL is not reachable at " + DbConnection.getUrl()
                    + " (driver loaded: " + DbConnection.isDriverLoaded() + "). "
                    + "Deployment will continue with in-memory seed data ("
                    + store.getAllProfiles().size() + " profiles, "
                    + store.getFlashDrops().size() + " flash drops, "
                    + store.getQuests("all").size() + " quests). "
                    + "Run sql/schema.sql + sql/seed.sql and place mysql-connector-j-8.0.33.jar in WEB-INF/lib/ to enable persistence.");
        }

        sce.getServletContext().setAttribute(SideQuestStore.CONTEXT_ATTR, store);
        sce.getServletContext().setAttribute(AuthService.CONTEXT_ATTR, authService);
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        sce.getServletContext().removeAttribute(SideQuestStore.CONTEXT_ATTR);
        sce.getServletContext().removeAttribute(AuthService.CONTEXT_ATTR);
    }
}
