package com.sidequest.service;

import com.sidequest.model.StudentProfile;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Arrays;
import java.util.Base64;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/** In-memory accounts with salted PBKDF2 password hashes. */
public class AuthService {
    public static final String CONTEXT_ATTR = "sideQuestAuth";
    private static final int ITERATIONS = 120000;
    private static final int KEY_LENGTH = 256;
    private final Map<String, Account> accounts = new ConcurrentHashMap<>();
    private final SecureRandom random = new SecureRandom();

    public synchronized StudentProfile register(String name, String handle, String email,
                                                  String password, SideQuestStore store) {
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
        store.addRegisteredProfile(profile);
        accounts.put(key, new Account(normalizedEmail, saltText, passwordHash));
        return profile;
    }

    public StudentProfile authenticate(String identity, String password, SideQuestStore store) {
        if (identity == null || password == null) return null;
        String value = identity.trim().toLowerCase();
        for (Map.Entry<String, Account> entry : accounts.entrySet()) {
            Account account = entry.getValue();
            if (entry.getKey().equals(normalize(value)) || account.email.equals(value)) {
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

    private String normalize(String handle) {
        String value = handle == null ? "" : handle.trim().toLowerCase();
        return value.startsWith("@") ? value : "@" + value;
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
