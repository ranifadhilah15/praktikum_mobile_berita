<?php

// ==========================================
// STATISTIK DASHBOARD ADMIN
// ==========================================

if ($action === 'stats' && $method === 'GET') {

    requireRole($db, 'admin');

    $data = [];

    foreach (
        ['articles', 'categories', 'comments', 'reactions']
        as $table
    ) {
        $data[$table] = (int)query($db,
            'SELECT COUNT(*) FROM ' . $table
        )->fetchColumn();
    }

    $data['members'] = (int)query($db,
        "SELECT COUNT(*) FROM users
         WHERE role = 'member'"
    )->fetchColumn();

    reply(200, [
        'data' => $data
    ]);
}

// ==========================================
// FITUR BARU - STATISTIK BERITA ADMIN
// ==========================================

if (
    $action === 'article_stats' &&
    $method === 'GET'
) {

    requireRole($db, 'admin');

    // ======================================
    // TOTAL BERITA
    // ======================================

    $totalArticles = (int)query($db,
        'SELECT COUNT(*) FROM articles'
    )->fetchColumn();

    // ======================================
    // TOTAL TAYANGAN
    // ======================================

    $totalViews = (int)query($db,
        'SELECT COALESCE(SUM(views), 0)
         FROM articles'
    )->fetchColumn();

    // ======================================
    // TOTAL LIKE
    // ======================================

    $totalLikes = (int)query($db,
        "SELECT COUNT(*) FROM reactions
         WHERE reaction_type = 'like'"
    )->fetchColumn();

    // ======================================
    // TOTAL DISLIKE
    // ======================================

    $totalDislikes = (int)query($db,
        "SELECT COUNT(*) FROM reactions
         WHERE reaction_type = 'dislike'"
    )->fetchColumn();

    // ======================================
    // TOTAL KOMENTAR
    // ======================================

    $totalComments = (int)query($db,
        'SELECT COUNT(*) FROM comments'
    )->fetchColumn();

    // ======================================
    // TOTAL BERITA DISIMPAN
    // ======================================

    $totalBookmarks = (int)query($db,
        'SELECT COUNT(*) FROM bookmarks'
    )->fetchColumn();

    // ======================================
    // STATISTIK BERDASARKAN KATEGORI
    // ======================================

    $categoryStats = query($db,
        'SELECT
            c.id,
            c.name,
            COUNT(a.id) AS total_articles,
            COALESCE(SUM(a.views), 0) AS total_views

         FROM categories c

         LEFT JOIN articles a
            ON a.category_id = c.id

         GROUP BY c.id, c.name

         ORDER BY total_articles DESC,
                  c.name ASC'
    )->fetchAll();

    foreach ($categoryStats as &$category) {

        $category['id'] =
            (int)$category['id'];

        $category['total_articles'] =
            (int)$category['total_articles'];

        $category['total_views'] =
            (int)$category['total_views'];
    }

    unset($category);

    // ======================================
    // 5 BERITA TERPOPULER
    // ======================================

    $popularArticles = query($db,
        "SELECT
            a.id,
            a.title,
            a.image_url,
            a.views,
            a.created_at,

            c.name AS category,

            (
                SELECT COUNT(*)
                FROM reactions r
                WHERE r.article_id = a.id
                AND r.reaction_type = 'like'
            ) AS likes,

            (
                SELECT COUNT(*)
                FROM reactions r
                WHERE r.article_id = a.id
                AND r.reaction_type = 'dislike'
            ) AS dislikes,

            (
                SELECT COUNT(*)
                FROM comments m
                WHERE m.article_id = a.id
            ) AS comments,

            (
                SELECT COUNT(*)
                FROM bookmarks b
                WHERE b.article_id = a.id
            ) AS bookmarks

         FROM articles a

         JOIN categories c
            ON c.id = a.category_id

         WHERE a.views > 0

         ORDER BY
            a.views DESC,
            likes DESC,
            a.id DESC

         LIMIT 5"
    )->fetchAll();

    foreach ($popularArticles as &$articleRow) {

        $articleRow['id'] =
            (int)$articleRow['id'];

        $articleRow['views'] =
            (int)$articleRow['views'];

        $articleRow['likes'] =
            (int)$articleRow['likes'];

        $articleRow['dislikes'] =
            (int)$articleRow['dislikes'];

        $articleRow['comments'] =
            (int)$articleRow['comments'];

        $articleRow['bookmarks'] =
            (int)$articleRow['bookmarks'];
    }

    unset($articleRow);

    // ======================================
    // STATISTIK SELURUH BERITA
    // ======================================

    $articleDetails = query($db,
        "SELECT
            a.id,
            a.title,
            a.image_url,
            a.views,
            a.created_at,

            c.name AS category,

            (
                SELECT COUNT(*)
                FROM reactions r
                WHERE r.article_id = a.id
                AND r.reaction_type = 'like'
            ) AS likes,

            (
                SELECT COUNT(*)
                FROM reactions r
                WHERE r.article_id = a.id
                AND r.reaction_type = 'dislike'
            ) AS dislikes,

            (
                SELECT COUNT(*)
                FROM comments m
                WHERE m.article_id = a.id
            ) AS comments,

            (
                SELECT COUNT(*)
                FROM bookmarks b
                WHERE b.article_id = a.id
            ) AS bookmarks

         FROM articles a

         JOIN categories c
            ON c.id = a.category_id

         ORDER BY a.views DESC,
                  a.id DESC"
    )->fetchAll();

    foreach ($articleDetails as &$articleRow) {

        $articleRow['id'] =
            (int)$articleRow['id'];

        $articleRow['views'] =
            (int)$articleRow['views'];

        $articleRow['likes'] =
            (int)$articleRow['likes'];

        $articleRow['dislikes'] =
            (int)$articleRow['dislikes'];

        $articleRow['comments'] =
            (int)$articleRow['comments'];

        $articleRow['bookmarks'] =
            (int)$articleRow['bookmarks'];
    }

    unset($articleRow);

    // ======================================
    // RESPONS STATISTIK BERITA
    // ======================================

    reply(200, [
        'data' => [

            'total_articles' => $totalArticles,

            'total_views' => $totalViews,

            'total_likes' => $totalLikes,

            'total_dislikes' => $totalDislikes,

            'total_comments' => $totalComments,

            'total_bookmarks' => $totalBookmarks,

            'category_stats' => $categoryStats,

            'popular_articles' => $popularArticles,

            'article_details' => $articleDetails
        ]
    ]);
}

// ==========================================
// MODERASI KOMENTAR
// ==========================================

if ($action === 'moderation' && $method === 'GET') {

    requireRole($db, 'admin');

    reply(200, [
        'data' => query($db,
            'SELECT m.*, u.name, u.avatar_url AS user_avatar, a.title
             FROM comments m
             JOIN users u ON u.id = m.user_id
             JOIN articles a ON a.id = m.article_id
             ORDER BY m.id DESC'
        )->fetchAll()
    ]);
}

// ==========================================
// LAPORAN KOMENTAR ADMIN
// ==========================================

if ($action === 'admin_comment_reports') {

    requireRole($db, 'admin');

    // ======================================
    // MENAMPILKAN DAFTAR LAPORAN
    // ======================================

    if ($method === 'GET') {

        $reports = query($db,
            "SELECT
                r.id,
                r.comment_id,
                r.reporter_id,
                r.reason,
                r.description,
                r.status,
                r.created_at,
                r.reviewed_at,
                m.comment,
                m.article_id,
                u.name AS comment_author,
                u.avatar_url AS comment_author_avatar,
                p.name AS reporter_name,
                p.avatar_url AS reporter_avatar,
                a.title AS article_title

             FROM comment_reports r

             JOIN comments m
                ON m.id = r.comment_id

             JOIN users u
                ON u.id = m.user_id

             JOIN users p
                ON p.id = r.reporter_id

             JOIN articles a
                ON a.id = m.article_id

             ORDER BY
                CASE
                    WHEN r.status = 'pending' THEN 0
                    ELSE 1
                END,
                r.id DESC"
        )->fetchAll();

        reply(200, [
            'data' => $reports
        ]);
    }

    // ======================================
    // MENANGANI LAPORAN KOMENTAR
    // ======================================

    if ($method === 'PUT') {

        // ID merupakan ID laporan.

        $report = query($db,
            'SELECT id, comment_id, status
             FROM comment_reports
             WHERE id = ?',
            [$id]
        )->fetch();

        if (!$report) {
            reply(404, [
                'message' => 'Laporan tidak ditemukan'
            ]);
        }

        if ($report['status'] !== 'pending') {
            reply(409, [
                'message' => 'Laporan sudah ditangani'
            ]);
        }

        $data = input();

        $decision = field($data, 'decision');

        if (!in_array(
            $decision,
            ['resolve', 'dismiss', 'delete_comment'],
            true
        )) {
            reply(422, [
                'message' => 'Tindakan tidak valid'
            ]);
        }

        // ==================================
        // ABAIKAN LAPORAN
        // ==================================

        if ($decision === 'dismiss') {

            $result = query($db,
                "UPDATE comment_reports
                 SET status = 'dismissed',
                     reviewed_at = CURRENT_TIMESTAMP
                 WHERE id = ?
                 AND status = 'pending'",
                [$id]
            );

            if (!$result->rowCount()) {
                reply(409, [
                    'message' => 'Laporan sudah ditangani'
                ]);
            }

            reply(200, [
                'message' => 'Laporan berhasil diabaikan'
            ]);
        }

        // ==================================
        // TANDAI LAPORAN SELESAI
        // ==================================

        if ($decision === 'resolve') {

            $result = query($db,
                "UPDATE comment_reports
                 SET status = 'resolved',
                     reviewed_at = CURRENT_TIMESTAMP
                 WHERE id = ?
                 AND status = 'pending'",
                [$id]
            );

            if (!$result->rowCount()) {
                reply(409, [
                    'message' => 'Laporan sudah ditangani'
                ]);
            }

            reply(200, [
                'message' => 'Laporan ditandai selesai'
            ]);
        }

        // ==================================
        // HAPUS KOMENTAR YANG DILAPORKAN
        // ==================================

        if ($decision === 'delete_comment') {

            $result = query($db,
                'DELETE FROM comments
                 WHERE id = ?
                 AND EXISTS (
                    SELECT 1 FROM comment_reports
                    WHERE id = ?
                    AND status = ?
                    AND comment_id = comments.id
                 )',
                [
                    $report['comment_id'],
                    $id,
                    'pending'
                ]
            );

            if (!$result->rowCount()) {
                reply(409, [
                    'message' => 'Komentar atau laporan sudah ditangani'
                ]);
            }

            reply(200, [
                'message' => 'Komentar berhasil dihapus'
            ]);
        }
    }
}

// ==========================================
// STATISTIK LAPORAN KOMENTAR
// ==========================================

if (
    $action === 'report_stats' &&
    $method === 'GET'
) {

    requireRole($db, 'admin');

    $data = query($db,
        "SELECT
            COUNT(*) AS total,

            COALESCE(
                SUM(status = 'pending'), 0
            ) AS pending,

            COALESCE(
                SUM(status = 'resolved'), 0
            ) AS resolved,

            COALESCE(
                SUM(status = 'dismissed'), 0
            ) AS dismissed

         FROM comment_reports"
    )->fetch();

    reply(200, [
        'data' => [
            'total' => (int)$data['total'],
            'pending' => (int)$data['pending'],
            'resolved' => (int)$data['resolved'],
            'dismissed' => (int)$data['dismissed']
        ]
    ]);
}

// ==========================================
// LAPORAN BERITA ADMIN
// ==========================================

if ($action === 'admin_article_reports') {
    $u = requireRole($db, 'admin');

    if ($method === 'GET') {
        $statusFilter = trim((string)($_GET['status'] ?? ''));
        $allowedFilters = ['', 'all', 'pending', 'reviewed', 'dismissed'];

        if (!in_array($statusFilter, $allowedFilters, true)) {
            reply(422, ['message' => 'Filter status tidak valid']);
        }

        $statsRow = query(
            $db,
            "SELECT
                COUNT(*) AS total,
                COALESCE(SUM(status = 'pending'), 0) AS pending,
                COALESCE(SUM(status = 'reviewed'), 0) AS reviewed,
                COALESCE(SUM(status = 'dismissed'), 0) AS dismissed
             FROM article_reports"
        )->fetch();

        $whereSql = '';
        $params = [];

        if ($statusFilter !== '' && $statusFilter !== 'all') {
            $whereSql = ' WHERE r.status = ?';
            $params[] = $statusFilter;
        }

        $items = query(
            $db,
            "SELECT
                r.id,
                r.article_id,
                a.title AS article_title,
                c.name AS category_name,
                c.icon AS category_icon,
                r.reporter_id,
                rep.name AS reporter_name,
                rep.email AS reporter_email,
                r.reason,
                r.details,
                r.status,
                r.admin_note,
                r.reviewed_by,
                rev.name AS reviewer_name,
                r.created_at,
                r.reviewed_at
             FROM article_reports r
             JOIN articles a ON a.id = r.article_id
             JOIN categories c ON c.id = a.category_id
             JOIN users rep ON rep.id = r.reporter_id
             LEFT JOIN users rev ON rev.id = r.reviewed_by"
            . $whereSql .
            " ORDER BY
                CASE WHEN r.status = 'pending' THEN 0 ELSE 1 END,
                r.id DESC",
            $params
        )->fetchAll();

        foreach ($items as &$item) {
            $item['id'] = (int)$item['id'];
            $item['article_id'] = (int)$item['article_id'];
            $item['reporter_id'] = (int)$item['reporter_id'];
            $item['reviewed_by'] = $item['reviewed_by'] === null ? null : (int)$item['reviewed_by'];
        }
        unset($item);

        reply(200, [
            'stats' => [
                'total' => (int)$statsRow['total'],
                'pending' => (int)$statsRow['pending'],
                'reviewed' => (int)$statsRow['reviewed'],
                'dismissed' => (int)$statsRow['dismissed'],
            ],
            'items' => $items,
        ]);
    }

    if ($method === 'PUT') {
        if ($id < 1) {
            reply(422, ['message' => 'ID laporan wajib']);
        }

        $report = query($db, 'SELECT id FROM article_reports WHERE id = ?', [$id])->fetch();
        if (!$report) {
            reply(404, ['message' => 'Laporan berita tidak ditemukan']);
        }

        $data = input();
        $newStatus = field($data, 'status');
        $adminNote = isset($data['admin_note']) ? field($data, 'admin_note') : '';

        if (!in_array($newStatus, ['reviewed', 'dismissed'], true)) {
            reply(422, ['message' => 'Status laporan tidak valid']);
        }

        if (mb_strlen($adminNote) > 1000) {
            reply(422, ['message' => 'Catatan admin maksimal 1000 karakter']);
        }

        $noteValue = $adminNote === '' ? null : $adminNote;

        query(
            $db,
            'UPDATE article_reports
             SET status = ?,
                 admin_note = ?,
                 reviewed_by = ?,
                 reviewed_at = CURRENT_TIMESTAMP
             WHERE id = ?',
            [$newStatus, $noteValue, $u['id'], $id]
        );

        reply(200, [
            'message' => $newStatus === 'reviewed'
                ? 'Laporan berita ditandai selesai'
                : 'Laporan berita diabaikan',
            'status' => $newStatus,
        ]);
    }

    if ($method === 'DELETE') {
        if ($id < 1) {
            reply(422, ['message' => 'ID laporan wajib']);
        }

        $s = query($db, 'DELETE FROM article_reports WHERE id = ?', [$id]);
        if (!$s->rowCount()) {
            reply(404, ['message' => 'Laporan berita tidak ditemukan']);
        }

        reply(200, ['message' => 'Laporan berita berhasil dihapus']);
    }
}

// ==========================================
// KELOLA MEMBER
// ==========================================

if ($action === 'members') {

    requireRole($db, 'admin');

    if ($method === 'GET') {

        reply(200, [
            'data' => query($db,
                "SELECT id, name, email, avatar_url, created_at
                 FROM users
                 WHERE role = 'member'
                 ORDER BY id DESC"
            )->fetchAll()
        ]);
    }

    if ($method === 'DELETE') {

        $s = query($db,
            "DELETE FROM users
             WHERE id = ?
             AND role = 'member'",
            [$id]
        );

        if (!$s->rowCount()) {
            reply(404, [
                'message' => 'Member tidak ditemukan'
            ]);
        }

        reply(200, [
            'message' => 'Member dihapus'
        ]);
    }
}