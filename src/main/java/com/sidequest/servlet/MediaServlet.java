package com.sidequest.servlet;

import com.sidequest.util.DbConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;

/**
 * Safely serves uploaded post media and quest cover images from the external UPLOAD_DIR
 * (default: C:/sidequest_data/uploads/posts) at /media/posts/*.
 */
@WebServlet(name = "com.sidequest.servlet.MediaServlet", urlPatterns = {"/media/posts/*"})
public class MediaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        if (pathInfo == null || pathInfo.isEmpty() || "/".equals(pathInfo)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Strip leading slash and block path traversal attempts
        String requested = pathInfo.startsWith("/") ? pathInfo.substring(1) : pathInfo;
        if (requested.isEmpty()
                || requested.contains("..")
                || requested.contains("/")
                || requested.contains("\\")
                || requested.indexOf('\0') >= 0) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid media path");
            return;
        }

        File uploadDir = DbConnection.getUploadDir();
        Path basePath = uploadDir.toPath().toAbsolutePath().normalize();
        Path targetPath = basePath.resolve(requested).normalize();

        if (!targetPath.startsWith(basePath) || !Files.isRegularFile(targetPath)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String contentType = resolveContentType(targetPath);
        resp.setContentType(contentType);
        resp.setHeader("Cache-Control", "public, max-age=86400");
        resp.setContentLengthLong(Files.size(targetPath));

        Files.copy(targetPath, resp.getOutputStream());
    }

    private String resolveContentType(Path filePath) {
        String name = filePath.getFileName().toString().toLowerCase(Locale.ROOT);
        if (name.endsWith(".jpg") || name.endsWith(".jpeg")) return "image/jpeg";
        if (name.endsWith(".png")) return "image/png";
        if (name.endsWith(".webp")) return "image/webp";
        if (name.endsWith(".gif")) return "image/gif";
        if (name.endsWith(".svg")) return "image/svg+xml";
        if (name.endsWith(".mp4")) return "video/mp4";
        if (name.endsWith(".webm")) return "video/webm";
        if (name.endsWith(".mov")) return "video/quicktime";

        try {
            String probed = Files.probeContentType(filePath);
            if (probed != null && !probed.trim().isEmpty()) {
                return probed;
            }
        } catch (IOException ignored) { }

        return "application/octet-stream";
    }
}
