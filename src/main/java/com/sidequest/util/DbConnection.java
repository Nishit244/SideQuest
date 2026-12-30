package com.sidequest.util;

import java.io.File;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Central JDBC connection helper for MySQL 8.0.46 (port 3307).
 * Reads DB_URL, DB_USER, and DB_PASSWORD from environment variables with local defaults.
 */
public final class DbConnection {
    private static final String DRIVER_CLASS = "com.mysql.cj.jdbc.Driver";

    public static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3307/sidequest?useSSL=false&allowPublicKeyRetrieval=true&useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Kolkata";
    public static final String DEFAULT_USER = "root";
    public static final String DEFAULT_PASSWORD = "";
    public static final String DEFAULT_UPLOAD_DIR = "C:\\sidequest_data\\uploads\\posts";

    private static final boolean DRIVER_LOADED;

    static {
        boolean loaded = false;
        try {
            Class.forName(DRIVER_CLASS);
            loaded = true;
        } catch (ClassNotFoundException e) {
            System.err.println("[SideQuest] WARNING: MySQL JDBC driver (" + DRIVER_CLASS
                    + ") not found on classpath. Drop mysql-connector-j-8.0.33.jar into "
                    + "src/main/webapp/WEB-INF/lib/ before connecting to MySQL.");
        }
        DRIVER_LOADED = loaded;
    }

    private DbConnection() {
        // Utility class
    }

    public static String getUrl() {
        String env = System.getenv("DB_URL");
        String url = (env != null && !env.trim().isEmpty()) ? env.trim() : DEFAULT_URL;
        String lower = url.toLowerCase();
        if (!lower.contains("useunicode=")) {
            url += (url.contains("?") ? "&" : "?") + "useUnicode=true";
        }
        if (!lower.contains("characterencoding=")) {
            url += (url.contains("?") ? "&" : "?") + "characterEncoding=UTF-8";
        }
        return url;
    }

    public static String getUser() {
        String env = System.getenv("DB_USER");
        return (env != null && !env.trim().isEmpty()) ? env.trim() : DEFAULT_USER;
    }

    public static String getPassword() {
        String env = System.getenv("DB_PASSWORD");
        return env != null ? env : DEFAULT_PASSWORD;
    }

    public static File getUploadDir() {
        String env = System.getenv("UPLOAD_DIR");
        String path = (env != null && !env.trim().isEmpty()) ? env.trim() : DEFAULT_UPLOAD_DIR;
        File dir = new File(path);
        if (!dir.exists()) {
            dir.mkdirs();
        }
        return dir;
    }

    public static boolean isDriverLoaded() {
        return DRIVER_LOADED;
    }

    public static Connection getConnection() throws SQLException {
        if (!DRIVER_LOADED) {
            throw new SQLException("MySQL JDBC driver (" + DRIVER_CLASS
                    + ") is not loaded. Add mysql-connector-j-8.0.33.jar to WEB-INF/lib/.");
        }
        return DriverManager.getConnection(getUrl(), getUser(), getPassword());
    }

    /**
     * Checks whether MySQL is currently reachable without throwing.
     */
    public static boolean testConnection() {
        if (!DRIVER_LOADED) {
            return false;
        }
        try (Connection conn = getConnection()) {
            return conn != null && conn.isValid(3);
        } catch (SQLException e) {
            return false;
        }
    }
}
