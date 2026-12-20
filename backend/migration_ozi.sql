-- ==========================================
-- NEWHUB - MIGRASI DATABASE BRANCH OZI
-- Fitur 8 (Like Komen) & Fitur 9 (Multi-Gambar Slide)
-- MySQL Community Server 8.x
-- ==========================================

USE newshub_rbac;

-- FITUR 8: TABEL COMMENT_LIKES
CREATE TABLE IF NOT EXISTS comment_likes (
    user_id INT UNSIGNED NOT NULL,
    comment_id INT UNSIGNED NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id, comment_id),

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    FOREIGN KEY (comment_id)
        REFERENCES comments(id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- FITUR 9: TABEL ARTICLE_IMAGES
CREATE TABLE IF NOT EXISTS article_images (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    article_id INT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    sort_order INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_article_images_sort (article_id, sort_order, id),

    FOREIGN KEY (article_id)
        REFERENCES articles(id)
        ON DELETE CASCADE
) ENGINE=InnoDB;
