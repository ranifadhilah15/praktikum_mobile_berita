
-- ==========================================
-- NEWHUB
-- MODUL 01: DATABASE MYSQL
-- MySQL Community Server 8.x
-- ==========================================

-- 1. MEMBUAT DATABASE
CREATE DATABASE IF NOT EXISTS newshub_rbac
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE newshub_rbac;


-- 2. TABEL USERS
CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(190) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin','member') NOT NULL DEFAULT 'member',
    avatar_url VARCHAR(500) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;


-- 3. TABEL SESSIONS
CREATE TABLE IF NOT EXISTS sessions (
    token_hash CHAR(64) PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    expires_at DATETIME NOT NULL,

    FOREIGN KEY(user_id)
    REFERENCES users(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;


-- 4. TABEL CATEGORIES
CREATE TABLE IF NOT EXISTS categories (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(60) NOT NULL UNIQUE,
    icon VARCHAR(50) DEFAULT NULL
) ENGINE=InnoDB;


-- 5. TABEL ARTICLES
CREATE TABLE IF NOT EXISTS articles (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id INT UNSIGNED NOT NULL,
    author_id INT UNSIGNED NOT NULL,
    title VARCHAR(180) NOT NULL,
    content TEXT NOT NULL,
    image_url VARCHAR(500),
    views INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY(category_id)
    REFERENCES categories(id)
    ON DELETE RESTRICT,

    FOREIGN KEY(author_id)
    REFERENCES users(id)
    ON DELETE RESTRICT
) ENGINE=InnoDB;


-- 6. TABEL COMMENTS
CREATE TABLE IF NOT EXISTS comments (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    article_id INT UNSIGNED NOT NULL,
    comment VARCHAR(1000) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    parent_id INT UNSIGNED DEFAULT NULL,

    FOREIGN KEY(user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

    FOREIGN KEY(article_id)
    REFERENCES articles(id)
    ON DELETE CASCADE,

    CONSTRAINT fk_comment_parent
    FOREIGN KEY(parent_id)
    REFERENCES comments(id)
    ON DELETE SET NULL
) ENGINE=InnoDB;


-- 7. TABEL REACTIONS
CREATE TABLE IF NOT EXISTS reactions (
    user_id INT UNSIGNED NOT NULL,
    article_id INT UNSIGNED NOT NULL,
    reaction_type ENUM('like','dislike') NOT NULL,

    PRIMARY KEY(user_id, article_id),

    FOREIGN KEY(user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

    FOREIGN KEY(article_id)
    REFERENCES articles(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;


-- 8. TABEL BOOKMARKS
CREATE TABLE IF NOT EXISTS bookmarks (
    user_id INT UNSIGNED NOT NULL,
    article_id INT UNSIGNED NOT NULL,

    PRIMARY KEY(user_id, article_id),

    FOREIGN KEY(user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

    FOREIGN KEY(article_id)
    REFERENCES articles(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;


-- 9. TABEL COMMENT_LIKES
CREATE TABLE IF NOT EXISTS comment_likes (
    user_id INT UNSIGNED NOT NULL,
    comment_id INT UNSIGNED NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY(user_id, comment_id),

    FOREIGN KEY(user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

    FOREIGN KEY(comment_id)
    REFERENCES comments(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;


-- 10. TABEL ARTICLE_IMAGES
CREATE TABLE IF NOT EXISTS article_images (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    article_id INT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    sort_order INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_article_images_sort (article_id, sort_order, id),

    FOREIGN KEY(article_id)
    REFERENCES articles(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;


-- 11. TABEL COMMENT_REPORTS
CREATE TABLE IF NOT EXISTS comment_reports (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    comment_id INT UNSIGNED NOT NULL,
    reporter_id INT UNSIGNED NOT NULL,
    reason VARCHAR(100) NOT NULL,
    description VARCHAR(500) DEFAULT NULL,
    status ENUM('pending', 'resolved', 'dismissed')
        NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP NULL DEFAULT NULL,

    UNIQUE KEY unique_report (comment_id, reporter_id),

    FOREIGN KEY(comment_id)
    REFERENCES comments(id)
    ON DELETE CASCADE,

    FOREIGN KEY(reporter_id)
    REFERENCES users(id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 12. TABEL READING_HISTORY
CREATE TABLE IF NOT EXISTS reading_history (
    user_id INT UNSIGNED NOT NULL,
    article_id INT UNSIGNED NOT NULL,
    read_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY(user_id, article_id),
    INDEX idx_reading_history_user_read (user_id, read_at DESC),

    FOREIGN KEY(user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

    FOREIGN KEY(article_id)
    REFERENCES articles(id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 13. TABEL NOTIFICATIONS
CREATE TABLE IF NOT EXISTS notifications (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    actor_id INT UNSIGNED DEFAULT NULL,
    article_id INT UNSIGNED DEFAULT NULL,
    type ENUM('like', 'comment', 'reply', 'article')
        NOT NULL DEFAULT 'comment',
    message VARCHAR(255) NOT NULL,
    is_read TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_notifications_user_created (user_id, is_read, id DESC),

    FOREIGN KEY(user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

    FOREIGN KEY(actor_id)
    REFERENCES users(id)
    ON DELETE SET NULL,

    FOREIGN KEY(article_id)
    REFERENCES articles(id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 14. TABEL ARTICLE_REPORTS
CREATE TABLE IF NOT EXISTS article_reports (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    article_id INT UNSIGNED NOT NULL,
    reporter_id INT UNSIGNED NOT NULL,
    reason VARCHAR(100) NOT NULL,
    details TEXT NULL,
    status ENUM('pending', 'reviewed', 'dismissed') NOT NULL DEFAULT 'pending',
    admin_note TEXT NULL,
    reviewed_by INT UNSIGNED NULL,
    reviewed_at TIMESTAMP NULL DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    UNIQUE KEY uq_article_reporter (article_id, reporter_id),
    INDEX idx_article_reports_status (status, id DESC),

    FOREIGN KEY (article_id)
    REFERENCES articles(id)
    ON DELETE CASCADE,

    FOREIGN KEY (reporter_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

    FOREIGN KEY (reviewed_by)
    REFERENCES users(id)
    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 15. MEMBUAT USER DATABASE KHUSUS APLIKASI
CREATE USER IF NOT EXISTS
'newshub_app'@'localhost'
IDENTIFIED BY 'NewsHubLab_2026!';

CREATE USER IF NOT EXISTS
'newshub_app'@'127.0.0.1'
IDENTIFIED BY 'NewsHubLab_2026!';

GRANT SELECT,INSERT,UPDATE,DELETE
ON newshub_rbac.*
TO 'newshub_app'@'localhost';

GRANT SELECT,INSERT,UPDATE,DELETE
ON newshub_rbac.*
TO 'newshub_app'@'127.0.0.1';


-- 16. DATA AWAL KATEGORI
INSERT IGNORE INTO categories(name)
VALUES
('Teknologi'),
('Pendidikan'),
('Kesehatan'),
('Olahraga'),
('Gaya Hidup');


-- 17. DATA AWAL ADMIN DAN MEMBER
INSERT IGNORE INTO users
(name,email,password_hash,role,avatar_url)
VALUES
(
    'Redaksi NewsHub',
    'admin@example.com',
    '$2y$12$tWP31EAYKP3pftXPiSniU.ax4WnJxKmRJ7qhCThIbZoTZDIKzUY72',
    'admin',
    'preset:royal'
),
(
    'Pembaca Demo',
    'member@example.com',
    '$2y$12$tWP31EAYKP3pftXPiSniU.ax4WnJxKmRJ7qhCThIbZoTZDIKzUY72',
    'member',
    'preset:ocean'
);


-- 18. DATA AWAL BERITA
INSERT INTO articles
(category_id,author_id,title,content,image_url)

SELECT
    c.id,
    u.id,
    'AI dan masa depan pembelajaran',
    'Teknologi kecerdasan buatan membuka peluang pembelajaran yang lebih adaptif. Mahasiswa dapat mengeksplorasi konsep, berlatih, dan mengevaluasi hasil secara mandiri. Literasi digital diperlukan agar informasi dapat diperiksa secara kritis.',
    'https://images.unsplash.com/photo-1518770660439-4636190af475?w=900'

FROM categories c
CROSS JOIN users u

WHERE c.name='Teknologi'
AND u.email='admin@example.com'
AND NOT EXISTS (
    SELECT 1 FROM articles
    WHERE title='AI dan masa depan pembelajaran'
);


INSERT INTO articles
(category_id,author_id,title,content,image_url)

SELECT
    c.id,
    u.id,
    'Ruang belajar dan budaya membaca',
    'Kebiasaan membaca dapat dikembangkan melalui kegiatan sederhana. Komunitas literasi memberi ruang bagi mahasiswa untuk bertukar gagasan, mendiskusikan bacaan, dan memperluas pengetahuan.',
    'https://images.unsplash.com/photo-1507842217343-583bb7270b66?w=900'

FROM categories c
CROSS JOIN users u

WHERE c.name='Pendidikan'
AND u.email='admin@example.com'
AND NOT EXISTS (
    SELECT 1 FROM articles
    WHERE title='Ruang belajar dan budaya membaca'
);


INSERT INTO articles
(category_id,author_id,title,content,image_url)

SELECT
    c.id,
    u.id,
    'Aktif bergerak di tengah kesibukan kuliah',
    'Berjalan kaki dan mengambil jeda dari aktivitas duduk merupakan contoh kebiasaan yang dapat disesuaikan dengan kondisi masing-masing. Aktivitas ringan dapat menjadi bagian dari rutinitas mahasiswa.',
    'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=900'

FROM categories c
CROSS JOIN users u

WHERE c.name='Kesehatan'
AND u.email='admin@example.com'
AND NOT EXISTS (
    SELECT 1 FROM articles
    WHERE title='Aktif bergerak di tengah kesibukan kuliah'
);

-- ==========================================
-- SELESAI: DATABASE NEWHUB
-- ==========================================
