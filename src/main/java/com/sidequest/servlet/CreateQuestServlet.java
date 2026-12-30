package com.sidequest.servlet;

import com.sidequest.model.Quest;
import com.sidequest.model.StudentProfile;
import com.sidequest.service.SessionUser;
import com.sidequest.service.SideQuestStore;
import com.sidequest.util.DbConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.UUID;

/**
 * Handles the Quick "Post a Quest (+)" modal form (including optional cover image upload)
 * and persists new quests to MySQL and the in-memory store.
 */
@WebServlet(name = "com.sidequest.servlet.CreateQuestServlet", urlPatterns = {"/create-quest"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,       // 1 MB
        maxFileSize = 10L * 1024L * 1024L,     // 10 MB
        maxRequestSize = 15L * 1024L * 1024L   // 15 MB
)
public class CreateQuestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String ctx = req.getContextPath();
        try {
            SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
            StudentProfile currentUser = SessionUser.get(req, store);
            if (currentUser == null) {
                resp.sendRedirect(ctx + "/auth");
                return;
            }
            if (!currentUser.isLead()) {
                String msg = "Account " + currentUser.getHandle() + " (role=" + currentUser.getRole() + ") is not a LEAD. Only Club & Lead accounts can post new quests.";
                getServletContext().log("[SideQuest] Rejected /create-quest: " + msg);
                resp.sendRedirect(ctx + "/home?postError=leadOnly&postErrorMsg=" + urlEncode(msg));
                return;
            }
            if (store.hasDisputedPayout(currentUser.getHandle())) {
                resp.sendRedirect(ctx + "/home?postError=disputed");
                return;
            }

            // Read cover file part first so multipart errors are caught cleanly before getParameter
            String uploadedCoverPath = null;
            try {
                Part coverPart = req.getPart("coverFile");
                if (coverPart != null && coverPart.getSize() > 0) {
                    uploadedCoverPath = saveCoverImage(coverPart);
                    if (uploadedCoverPath == null) {
                        resp.sendRedirect(ctx + "/home?postError=coverType");
                        return;
                    }
                }
            } catch (IllegalStateException ex) {
                System.err.println("[SideQuest] ERROR: Uploaded quest cover exceeded multipart size limits: " + ex.getMessage());
                ex.printStackTrace();
                resp.sendRedirect(ctx + "/home?postError=coverSize");
                return;
            } catch (ServletException ex) {
                // Non-multipart submission is still allowed; only log unexpected multipart errors
                String contentType = req.getContentType();
                if (contentType != null && contentType.toLowerCase(Locale.ROOT).startsWith("multipart/")) {
                    System.err.println("[SideQuest] ERROR: Failed reading coverFile part: " + ex.getMessage());
                    ex.printStackTrace();
                    resp.sendRedirect(ctx + "/home?postError=coverUpload");
                    return;
                }
            } catch (IOException ex) {
                System.err.println("[SideQuest] ERROR: Failed saving quest cover image to disk: " + ex.getMessage());
                ex.printStackTrace();
                resp.sendRedirect(ctx + "/home?postError=coverStorage");
                return;
            }

            String title = req.getParameter("title");
            String description = req.getParameter("description");
            String type = req.getParameter("type");
            String payoutStr = req.getParameter("payout");
            String timeWindow = req.getParameter("timeWindow");
            String location = req.getParameter("location");
            boolean skillGated = "on".equalsIgnoreCase(req.getParameter("skillGated"))
                    || "true".equalsIgnoreCase(req.getParameter("skillGated"));
            String requiredSkill = req.getParameter("requiredSkill");
            String spotsStr = req.getParameter("totalSpots");
            boolean squadAllowed = "on".equalsIgnoreCase(req.getParameter("squadAllowed"))
                    || "true".equalsIgnoreCase(req.getParameter("squadAllowed"));

            String coverImageUrl = req.getParameter("coverImageUrl");
            coverImageUrl = (coverImageUrl != null && !coverImageUrl.trim().isEmpty()) ? coverImageUrl.trim() : null;
            if (uploadedCoverPath != null) {
                coverImageUrl = uploadedCoverPath;
            }

            int payout = 300;
            try {
                payout = Integer.parseInt(payoutStr);
            } catch (Exception ignored) { }

            int totalSpots = 1;
            try {
                totalSpots = Integer.parseInt(spotsStr);
            } catch (Exception ignored) { }

            if (title == null || title.trim().isEmpty()) {
                resp.sendRedirect(ctx + "/home?postError=titleRequired");
                return;
            }

            String safeType = Quest.TYPE_SHIFT.equals(type) ? Quest.TYPE_SHIFT : Quest.TYPE_DIGITAL;
            Quest created = store.createQuest(
                    title.trim(),
                    (description == null || description.trim().isEmpty()) ? "Posted live during SideQuest campus demo." : description.trim(),
                    safeType,
                    payout,
                    (timeWindow == null || timeWindow.trim().isEmpty()) ? "Flexible today" : timeWindow.trim(),
                    (location == null || location.trim().isEmpty()) ? (Quest.TYPE_SHIFT.equals(safeType) ? "Matunga Campus" : "Remote / WhatsApp Drop") : location.trim(),
                    skillGated,
                    requiredSkill,
                    totalSpots,
                    squadAllowed,
                    currentUser.getHandle(),
                    coverImageUrl
            );

            getServletContext().log("[SideQuest] Created quest " + created.getId() + " in MySQL by " + currentUser.getHandle());
            resp.sendRedirect(ctx + "/home?posted=1");
        } catch (Exception ex) {
            String errMsg = ex.getMessage();
            if (errMsg == null || errMsg.trim().isEmpty()) {
                errMsg = ex.getClass().getSimpleName();
            }
            if (errMsg.length() > 220) {
                errMsg = errMsg.substring(0, 220);
            }
            getServletContext().log("[SideQuest] ERROR: Unexpected failure in CreateQuestServlet: " + errMsg, ex);
            System.err.println("[SideQuest] ERROR: Unexpected failure in CreateQuestServlet: " + errMsg);
            ex.printStackTrace();
            if (!resp.isCommitted()) {
                resp.sendRedirect(ctx + "/home?postError=server&postErrorMsg=" + urlEncode(errMsg));
            }
        }
    }

    private String urlEncode(String value) {
        try {
            return URLEncoder.encode(value == null ? "" : value, StandardCharsets.UTF_8.name());
        } catch (Exception ignored) {
            return "";
        }
    }

    private String saveCoverImage(Part part) throws IOException {
        String originalName = extractFileName(part);
        String contentType = part.getContentType() == null ? "" : part.getContentType().toLowerCase(Locale.ROOT);
        String ext = extractExtension(originalName);
        boolean hasAllowedImageExt = ext.matches("\\.(jpg|jpeg|png|webp|gif)");
        boolean isImage = contentType.startsWith("image/")
                || (contentType.equals("application/octet-stream") && hasAllowedImageExt)
                || (contentType.isEmpty() && hasAllowedImageExt);
        if (!isImage) {
            return null;
        }

        String safeExt = hasAllowedImageExt ? ext : safeImageExtension(contentType);
        String fileName = "quest-" + UUID.randomUUID().toString().replace("-", "") + safeExt;

        File uploadDir = DbConnection.getUploadDir();
        if (!uploadDir.exists() && !uploadDir.mkdirs()) {
            throw new IOException("Could not create upload directory: " + uploadDir.getAbsolutePath());
        }

        File target = new File(uploadDir, fileName);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, target.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }
        return "/media/posts/" + fileName;
    }

    private String extractFileName(Part part) {
        String header = part.getHeader("content-disposition");
        if (header == null) return "";
        for (String token : header.split(";")) {
            token = token.trim();
            if (token.startsWith("filename=")) {
                String name = token.substring("filename=".length()).trim().replace("\"", "");
                int slash = Math.max(name.lastIndexOf('/'), name.lastIndexOf('\\'));
                return slash >= 0 ? name.substring(slash + 1) : name;
            }
        }
        return "";
    }

    private String extractExtension(String originalName) {
        if (originalName == null || !originalName.contains(".")) return "";
        return originalName.substring(originalName.lastIndexOf('.')).toLowerCase(Locale.ROOT);
    }

    private String safeImageExtension(String contentType) {
        if (contentType.contains("png")) return ".png";
        if (contentType.contains("webp")) return ".webp";
        if (contentType.contains("gif")) return ".gif";
        return ".jpg";
    }
}
