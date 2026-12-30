package com.sidequest.model;

/**
 * Represents an Instagram-style image or video showcase post on a student's profile.
 */
public class ProfilePost {
    public static final String MEDIA_IMAGE = "image";
    public static final String MEDIA_VIDEO = "video";

    private final String id;
    private final String authorHandle;
    private final String mediaPath;
    private final String mediaType;
    private final String caption;
    private final String tag;
    private final String createdAt;

    public ProfilePost(String id, String authorHandle, String mediaPath, String mediaType,
                       String caption, String tag, String createdAt) {
        this.id = id;
        this.authorHandle = authorHandle;
        this.mediaPath = mediaPath;
        this.mediaType = mediaType;
        this.caption = caption == null ? "" : caption;
        this.tag = tag == null ? "" : tag;
        this.createdAt = createdAt == null ? "Just now" : createdAt;
    }

    public String getId() { return id; }
    public String getAuthorHandle() { return authorHandle; }
    public String getMediaPath() { return mediaPath; }
    public String getMediaType() { return mediaType; }
    public String getCaption() { return caption; }
    public String getTag() { return tag; }
    public String getCreatedAt() { return createdAt; }
    public boolean isVideo() { return MEDIA_VIDEO.equalsIgnoreCase(mediaType); }
}
