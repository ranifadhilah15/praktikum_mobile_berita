USE newshub_rbac;

SET @sql = IF(
    EXISTS(
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = 'newshub_rbac'
        AND TABLE_NAME = 'categories'
        AND COLUMN_NAME = 'icon'
    ),
    'SELECT 1',
    'ALTER TABLE categories ADD COLUMN icon VARCHAR(50) DEFAULT NULL'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE categories SET icon = CASE name
    WHEN 'Teknologi' THEN 'technology'
    WHEN 'Pendidikan' THEN 'education'
    WHEN 'Kesehatan' THEN 'health'
    WHEN 'Olahraga' THEN 'sports'
    WHEN 'Gaya Hidup' THEN 'lifestyle'
    WHEN 'Bisnis dan Ekonomi' THEN 'business'
    ELSE 'general'
END
WHERE icon IS NULL OR icon = '';
