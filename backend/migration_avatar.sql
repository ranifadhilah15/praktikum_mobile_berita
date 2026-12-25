USE newshub_rbac;

ALTER TABLE users
ADD COLUMN avatar_url VARCHAR(500) DEFAULT NULL AFTER role;

UPDATE users
SET avatar_url = 'preset:royal'
WHERE role = 'admin' AND avatar_url IS NULL;

UPDATE users
SET avatar_url = 'preset:ocean'
WHERE role = 'member' AND avatar_url IS NULL;
