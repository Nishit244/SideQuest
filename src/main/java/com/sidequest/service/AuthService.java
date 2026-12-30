package com.sidequest.service;

import com.sidequest.model.StudentProfile;
import com.sidequest.util.DbConnection;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.Base64;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/**
 * Account service with salted PBKDF2WithHmacSHA256 password hashes.
 * Uses MySQL via JDBC PreparedStatement when reachable, with an in-memory fallback.
 */
public class AuthService {
    public static final String CONTEXT_ATTR = "sideQuestAuth";
    private static final int ITERATIONS = 120000;
    private static final int KEY_LENGTH = 256;
    private final Map<String, Account> accounts = new ConcurrentHashMap<>();
    private final SecureRandom random = new SecureRandom();
    private volatile boolean dbEnabled = false;

    public void setDbEnabled(boolean dbEnabled) {
        this.dbEnabled = dbEnabled;
    }

    public boolean isDbEnabled() {
        return dbEnabled;
    }

    public synchronized StudentProfile register(String name, String handle, String email,
                                                  String password, SideQuestStore store) {
        return register(name, handle, email, password, StudentProfile.ROLE_PEER, store);
    }

    public synchronized StudentProfile register(String name, String handle, String email,
                                                  String password, String role, SideQuestStore store) {
        String key = normalize(handle);
        String normalizedEmail = email.trim().toLowerCase();
        if (store.hasProfile(key) || accounts.containsKey(key) || emailExists(normalizedEmail)) {
            return null;
        }
        byte[] salt = new byte[16];
        random.nextBytes(salt);
        String saltText = Base64.getEncoder().encodeToString(salt);
        String passwordHash = hash(password.toCharArray(), salt);

        StudentProfile profile = new StudentProfile(key, name.trim(), "Student", "Mumbai Campus",
                "New to SideQuest • ready for new quests", initials(name),
                "linear-gradient(135deg, #6366f1 0%, #a855f7 55%, #ec4899 100%)",
                "Available", 0, 0);
        profile.setRole(role);

        store.addRegisteredProfile(profile);

        if (dbEnabled) {
            String sql = "INSERT INTO accounts (handle, email, password_salt, password_hash) VALUES (?, ?, ?, ?)";
            try (Connection conn = DbConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, key);
                ps.setString(2, normalizedEmail);
                ps.setString(3, saltText);
                ps.setString(4, passwordHash);
                ps.executeUpdate();
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to persist account to MySQL ("
                        + ex.getMessage() + "). Kept in memory.");
            }
        }

        accounts.put(key, new Account(normalizedEmail, saltText, passwordHash));
        return profile;
    }

    public StudentProfile authenticate(String identity, String password, SideQuestStore store) {
        if (identity == null || password == null) return null;
        String value = identity.trim().toLowerCase();
        if (value.isEmpty()) return null;
        String bareHandle = stripLeadingAt(value);

        if (dbEnabled) {
            String sql = "SELECT handle, email, password_salt, password_hash FROM accounts "
                    + "WHERE LOWER(handle) = ? OR LOWER(email) = ? LIMIT 1";
            try (Connection conn = DbConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, "@" + bareHandle);
                ps.setString(2, value);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        String storedHandle = rs.getString("handle");
                        String saltText = rs.getString("password_salt");
                        String storedHash = rs.getString("password_hash");
                        byte[] salt = Base64.getDecoder().decode(saltText);
                        String candidate = hash(password.toCharArray(), salt);
                        boolean matches = MessageDigest.isEqual(
                                candidate.getBytes(StandardCharsets.UTF_8),
                                storedHash.getBytes(StandardCharsets.UTF_8));
                        return matches ? store.findProfile(storedHandle) : null;
                    }
                }
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: MySQL auth query failed ("
                        + ex.getMessage() + "). Falling back to in-memory accounts.");
            }
        }

        for (Map.Entry<String, Account> entry : accounts.entrySet()) {
            Account account = entry.getValue();
            String storedHandle = stripLeadingAt(entry.getKey().trim().toLowerCase());
            String storedEmail = account.email == null ? "" : account.email.trim().toLowerCase();
            if ((!bareHandle.isEmpty() && storedHandle.equals(bareHandle)) || storedEmail.equals(value)) {
                byte[] salt = Base64.getDecoder().decode(account.salt);
                String candidate = hash(password.toCharArray(), salt);
                boolean matches = MessageDigest.isEqual(
                        candidate.getBytes(StandardCharsets.UTF_8),
                        account.passwordHash.getBytes(StandardCharsets.UTF_8));
                return matches ? store.findProfile(entry.getKey()) : null;
            }
        }
        return null;
    }

    private boolean emailExists(String email) {
        if (dbEnabled) {
            String sql = "SELECT 1 FROM accounts WHERE LOWER(email) = ? LIMIT 1";
            try (Connection conn = DbConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, email);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return true;
                    }
                }
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: MySQL email check failed ("
                        + ex.getMessage() + "). Checking in-memory accounts.");
            }
        }
        for (Account account : accounts.values()) {
            if (account.email.equals(email)) return true;
        }
        return false;
    }

    private String hash(char[] password, byte[] salt) {
        PBEKeySpec spec = new PBEKeySpec(password, salt, ITERATIONS, KEY_LENGTH);
        try {
            byte[] result = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                    .generateSecret(spec).getEncoded();
            return Base64.getEncoder().encodeToString(result);
        } catch (Exception ex) {
            throw new IllegalStateException("Password hashing is unavailable", ex);
        } finally {
            spec.clearPassword();
            Arrays.fill(password, '\0');
        }
    }

    private String stripLeadingAt(String raw) {
        String value = raw == null ? "" : raw.trim().toLowerCase();
        while (value.startsWith("@")) {
            value = value.substring(1);
        }
        return value;
    }

    private String normalize(String handle) {
        String bare = stripLeadingAt(handle);
        return bare.isEmpty() ? "" : "@" + bare;
    }

    private String initials(String name) {
        String[] parts = name.trim().split("\\s+");
        return parts.length > 1
                ? ("" + parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase()
                : parts[0].substring(0, 1).toUpperCase();
    }

    private static class Account {
        final String email, salt, passwordHash;
        Account(String email, String salt, String passwordHash) {
            this.email = email; this.salt = salt; this.passwordHash = passwordHash;
        }
    }
}
