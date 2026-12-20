USE newshub_rbac;

ALTER TABLE comments
ADD COLUMN parent_id INT UNSIGNED DEFAULT NULL,
ADD CONSTRAINT fk_comment_parent
FOREIGN KEY (parent_id)
REFERENCES comments(id)
ON DELETE SET NULL;