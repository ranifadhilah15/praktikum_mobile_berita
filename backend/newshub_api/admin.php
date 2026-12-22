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