USE newshub_rbac;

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

    FOREIGN KEY (comment_id)
        REFERENCES comments(id)
        ON DELETE CASCADE,

    FOREIGN KEY (reporter_id)
        REFERENCES users(id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;