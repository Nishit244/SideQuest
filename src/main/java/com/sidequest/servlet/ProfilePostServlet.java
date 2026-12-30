package com.sidequest.servlet;

import com.sidequest.model.ProfilePost;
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
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.UUID;

/**
 * Handles image/video uploads for the Instagram-style "Posts & Reels" Campus Showcase on profile.jsp.
 */
@WebServlet(name = "com.sidequest.servlet.ProfilePostServlet", urlPatterns = {"/profile-post"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,       // 1 MB
        maxFileSize = 10L * 1024L * 1024L,     // 10 MB
        maxRequestSize = 15L * 1024L * 1024L   // 15 MB
)
public class ProfilePostServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String ctx = req.getContextPath();
        StudentProfile currentUser = null;
        try {
            SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
            currentUser = SessionUser.get(req, store);
            if (currentUser == null) {
                resp.sendRedirect(ctx + "/auth");
                return;
            }

            Part mediaPart = null;
            try {
                mediaPart = req.getPart("media");
            } catch (Exception ex) {
                System.err.println("[SideQuest] ERROR: Failed reading profile post media part: " + ex.getMessage());
                ex.printStackTrace();
                resp.sendRedirect(ctx + "/profile?handle=" + currentUser.getHandle() + "&postError=upload");
                return;
            }

            if (mediaPart == null || mediaPart.getSize() <= 0) {
                resp.sendRedirect(ctx + "/profile?handle=" + currentUser.getHandle() + "&postError=empty");
                return;
            }

            String originalName = extractFileName(mediaPart);
            String contentType = mediaPart.getContentType() == null ? "" : mediaPart.getContentType().toLowerCase(Locale.ROOT);
            String ext = extractExtension(originalName);
            boolean hasAllowedImageExt = ext.matches("\\.(jpg|jpeg|png|webp|gif)");
            boolean hasAllowedVideoExt = ext.matches("\\.(mp4|webm|mov)");
            boolean isImage = contentType.startsWith("image/")
                    || (contentType.equals("application/octet-stream") && hasAllowedImageExt)
                    || (contentType.isEmpty() && hasAllowedImageExt);
            boolean isVideo = contentType.equals("video/mp4")
                    || contentType.equals("video/webm")
                    || contentType.equals("video/quicktime")
                    || (contentType.equals("application/octet-stream") && hasAllowedVideoExt)
                    || (contentType.isEmpty() && hasAllowedVideoExt);
            if (!isImage && !isVideo) {
                resp.sendRedirect(ctx + "/profile?handle=" + currentUser.getHandle() + "&postError=type");
                return;
            }

            String safeExt = safeExtension(originalName, contentType, isVideo);
            String fileName = UUID.randomUUID().toString().replace("-", "") + safeExt;

            File uploadDir = DbConnection.getUploadDir();
            if (!uploadDir.exists() && !uploadDir.mkdirs()) {
                resp.sendRedirect(ctx + "/profile?handle=" + currentUser.getHandle() + "&postError=storage");
                return;
            }

            File target = new File(uploadDir, fileName);
            try (InputStream in = mediaPart.getInputStream()) {
                Files.copy(in, target.toPath(), StandardCopyOption.REPLACE_EXISTING);
            }

            String caption = trimMax(req.getParameter("caption"), 400);
            String tag = trimMax(req.getParameter("tag"), 24);
            String mediaType = isVideo ? ProfilePost.MEDIA_VIDEO : ProfilePost.MEDIA_IMAGE;
            String mediaPath = "/media/posts/" + fileName;

            store.addProfilePost(currentUser.getHandle(), mediaPath, mediaType, caption, tag);

            resp.sendRedirect(ctx + "/profile?handle=" + currentUser.getHandle() + "&posted=1");
        } catch (Exception ex) {
            System.err.println("[SideQuest] ERROR: Unexpected failure in ProfilePostServlet: " + ex.getMessage());
            ex.printStackTrace();
            if (!resp.isCommitted()) {
                if (currentUser != null) {
                    resp.sendRedirect(ctx + "/profile?handle=" + currentUser.getHandle() + "&postError=server");
                } else {
                    resp.sendRedirect(ctx + "/home?postError=server");
                }
            }
        }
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

    private String safeExtension(String originalName, String contentType, boolean isVideo) {
        String candidate = extractExtension(originalName);
        if (candidate.matches("\\.(jpg|jpeg|png|webp|gif|mp4|webm|mov)")) {
            return candidate;
        }
        if (isVideo) {
            if (contentType.contains("webm")) return ".webm";
            if (contentType.contains("quicktime")) return ".mov";
            return ".mp4";
        }
        if (contentType.contains("png")) return ".png";
        if (contentType.contains("webp")) return ".webp";
        if (contentType.contains("gif")) return ".gif";
        return ".jpg";
    }

    private String trimMax(String val, int max) {
        if (val == null) return "";
        String trimmed = val.trim();
        return trimmed.length() > max ? trimmed.substring(0, max) : trimmed;
    }
}
