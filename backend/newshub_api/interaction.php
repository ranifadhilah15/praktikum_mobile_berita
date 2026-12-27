
<?php

// ==========================================
// KOMENTAR DAN BALASAN KOMENTAR
// ==========================================

if ($action === 'comments') {

    // ======================================
    // MENAMPILKAN KOMENTAR DAN BALASAN
    // ======================================

    if ($method === 'GET') {

        article($db, $id);

        $u = currentUser($db, true);
        $memberId = ($u && $u['role'] === 'member') ? (int)$u['id'] : 0;

        $comments = query($db,
            'SELECT
                m.*,
                u.name,
                u.avatar_url AS user_avatar,
                pu.name AS parent_name,
                (SELECT COUNT(*) FROM comment_likes cl WHERE cl.comment_id = m.id) AS like_count,
                EXISTS(SELECT 1 FROM comment_likes cl2 WHERE cl2.comment_id = m.id AND cl2.user_id = ?) AS liked_by_me

             FROM comments m

             JOIN users u
                ON m.user_id = u.id

             LEFT JOIN comments p
                ON m.parent_id = p.id
                AND p.article_id = m.article_id

             LEFT JOIN users pu
                ON p.user_id = pu.id

             WHERE m.article_id = ?

             ORDER BY m.id DESC',
            [$memberId, $id]
        )->fetchAll();

        foreach ($comments as &$row) {

            $row['id'] = (int)$row['id'];

            $row['user_id'] = (int)$row['user_id'];

            $row['article_id'] = (int)$row['article_id'];

            $row['parent_id'] = $row['parent_id'] === null
                ? null
                : (int)$row['parent_id'];

            $row['like_count'] = (int)$row['like_count'];

            $row['liked_by_me'] = $memberId > 0 && (bool)$row['liked_by_me'];
        }

        unset($row);

        reply(200, [
            'data' => $comments
        ]);
    }

    // ======================================
    // MENGIRIM KOMENTAR ATAU BALASAN
    // ======================================

    if ($method === 'POST') {

        $u = requireRole($db, 'member');

        $articleData = article($db, $id);

        $data = input();

        $text = trim(field($data, 'comment'));

        // Validasi isi komentar.

        if (
            mb_strlen($text) < 1 ||
            mb_strlen($text) > 1000
        ) {
            reply(422, [
                'message' => 'Komentar 1–1000 karakter'
            ]);
        }

        // Komentar biasa tidak memiliki parent_id.

        $parentId = null;
        $parent = null;

        // Memeriksa apakah komentar berupa balasan.

        if (
            isset($data['parent_id']) &&
            $data['parent_id'] !== ''
        ) {

            $parentId = filter_var(
                $data['parent_id'],
                FILTER_VALIDATE_INT,
                [
                    'options' => [
                        'min_range' => 1
                    ]
                ]
            );

            if ($parentId === false) {
                reply(422, [
                    'message' => 'ID komentar balasan tidak valid'
                ]);
            }

            // Memastikan komentar yang dibalas tersedia.

            $parent = query($db,
                'SELECT id, user_id, article_id, parent_id
                 FROM comments
                 WHERE id = ?',
                [$parentId]
            )->fetch();

            if (!$parent) {
                reply(404, [
                    'message' => 'Komentar yang dibalas tidak ditemukan'
                ]);
            }

            // Komentar harus berasal dari berita yang sama.

            if ((int)$parent['article_id'] !== $id) {
                reply(422, [
                    'message' => 'Komentar bukan berasal dari berita ini'
                ]);
            }
        }

        // Menyimpan komentar atau balasan.

        try {

            query($db,
                'INSERT INTO comments
                 (
                    user_id,
                    article_id,
                    comment,
                    parent_id
                 )
                 VALUES (?, ?, ?, ?)',
                [
                    $u['id'],
                    $id,
                    $text,
                    $parentId
                ]
            );

        } catch (PDOException $e) {

            if (
                $parentId !== null &&
                (int)($e->errorInfo[1] ?? 0) === 1452
            ) {
                reply(409, [
                    'message' => 'Komentar yang dibalas sudah tidak tersedia'
                ]);
            }

            throw $e;
        }

        $actorId = (int)$u['id'];
        $authorId = (int)$articleData['author_id'];
        $parentOwnerId = $parent ? (int)$parent['user_id'] : 0;

        if ($parentOwnerId > 0) {
            addNotification(
                $db,
                $parentOwnerId,
                $actorId,
                $id,
                'reply',
                'membalas komentar Anda pada berita "' . $articleData['title'] . '"'
            );
        }

        if ($authorId > 0 && $authorId !== $parentOwnerId) {
            addNotification(
                $db,
                $authorId,
                $actorId,
                $id,
                'comment',
                'mengomentari berita "' . $articleData['title'] . '"'
            );
        }

        reply(201, [
            'message' => $parentId === null
                ? 'Komentar berhasil dikirim'
                : 'Balasan berhasil dikirim'
        ]);
    }

    // ======================================
    // MENGHAPUS KOMENTAR ATAU BALASAN
    // ======================================

    if ($method === 'DELETE') {

        // ID merupakan ID komentar.

        $u = currentUser($db);

        $m = query($db,
            'SELECT user_id
             FROM comments
             WHERE id = ?',
            [$id]
        )->fetch();

        if (!$m) {
            reply(404, [
                'message' => 'Komentar tidak ditemukan'
            ]);
        }

        // Hanya pemilik komentar atau admin
        // yang dapat menghapus komentar.

        if (
            $u['role'] !== 'admin' &&
            (int)$u['id'] !== (int)$m['user_id']
        ) {
            reply(403, [
                'message' => 'Bukan komentar Anda'
            ]);
        }

        query($db,
            'DELETE FROM comments
             WHERE id = ?',
            [$id]
        );

        reply(200, [
            'message' => 'Komentar berhasil dihapus'
        ]);
    }
}

// ==========================================
// LIKE KOMENTAR
// ==========================================

if ($action === 'comment_likes' && ($method === 'PUT' || $method === 'POST')) {
    $u = requireRole($db, 'member');

    $commentRow = $id > 0
        ? query($db, 'SELECT id, user_id, article_id FROM comments WHERE id = ?', [$id])->fetch()
        : false;

    if (!$commentRow) {
        reply(404, ['message' => 'Komentar tidak ditemukan']);
    }

    $exists = query(
        $db,
        'SELECT 1 FROM comment_likes WHERE user_id = ? AND comment_id = ?',
        [$u['id'], $id]
    )->fetchColumn();

    if ($exists) {
        query(
            $db,
            'DELETE FROM comment_likes WHERE user_id = ? AND comment_id = ?',
            [$u['id'], $id]
        );
        $liked = false;
    } else {
        query(
            $db,
            'INSERT IGNORE INTO comment_likes(user_id, comment_id) VALUES(?, ?)',
            [$u['id'], $id]
        );
        $liked = true;

        addNotification(
            $db,
            (int) $commentRow['user_id'],
            (int) $u['id'],
            (int) $commentRow['article_id'],
            'like',
            'menyukai komentar Anda'
        );
    }

    $likeCount = (int) query(
        $db,
        'SELECT COUNT(*) FROM comment_likes WHERE comment_id = ?',
        [$id]
    )->fetchColumn();

    reply(200, [
        'message' => $liked ? 'Komentar disukai' : 'Like komentar dibatalkan',
        'liked' => $liked,
        'like_count' => $likeCount,
    ]);
}

// ==========================================
// LAPORAN KOMENTAR
// ==========================================

if ($action === 'comment_reports') {

    // ======================================
    // MELIHAT LAPORAN MILIK MEMBER
    // ======================================

    if ($method === 'GET') {

        $u = requireRole($db, 'member');

        $reports = query($db,
            'SELECT id, comment_id, reason,
                    description, status,
                    created_at, reviewed_at
             FROM comment_reports
             WHERE reporter_id = ?
             ORDER BY id DESC',
            [$u['id']]
        )->fetchAll();

        reply(200, [
            'data' => $reports
        ]);
    }

    // ======================================
    // MENGIRIM LAPORAN KOMENTAR
    // ======================================

    if ($method === 'POST') {

        $u = requireRole($db, 'member');

        // ID merupakan ID komentar yang dilaporkan.

        $comment = query($db,
            'SELECT id, user_id, article_id
             FROM comments
             WHERE id = ?',
            [$id]
        )->fetch();

        // Memastikan komentar tersedia.

        if (!$comment) {
            reply(404, [
                'message' => 'Komentar tidak ditemukan'
            ]);
        }

        // Member tidak boleh melaporkan
        // komentarnya sendiri.

        if ((int)$comment['user_id'] === (int)$u['id']) {
            reply(403, [
                'message' => 'Anda tidak dapat melaporkan komentar sendiri'
            ]);
        }

        // Mengambil data laporan.

        $data = input();

        $reason = field($data, 'reason');

        $description = isset($data['description'])
            ? field($data, 'description')
            : '';

        // Pilihan alasan laporan.

        $allowedReasons = [
            'Spam',
            'Bahasa kasar',
            'Konten tidak pantas',
            'Pelecehan',
            'Lainnya'
        ];

        // Validasi alasan laporan.

        if (!in_array($reason, $allowedReasons, true)) {
            reply(422, [
                'message' => 'Pilih alasan laporan yang valid'
            ]);
        }

        // Validasi keterangan tambahan.

        if (mb_strlen($description) > 500) {
            reply(422, [
                'message' => 'Keterangan maksimal 500 karakter'
            ]);
        }

        if (
            $reason === 'Lainnya' &&
            trim($description) === ''
        ) {
            reply(422, [
                'message' => 'Masukkan keterangan tambahan'
            ]);
        }

        // Memeriksa apakah komentar sudah dilaporkan.

        $existing = query($db,
            'SELECT id
             FROM comment_reports
             WHERE comment_id = ?
             AND reporter_id = ?',
            [$id, $u['id']]
        )->fetch();

        if ($existing) {
            reply(409, [
                'message' => 'Anda sudah melaporkan komentar ini'
            ]);
        }

        // Menyimpan laporan ke database.

        try {

            query($db,
                'INSERT INTO comment_reports
                 (
                    comment_id,
                    reporter_id,
                    reason,
                    description,
                    status
                 )
                 VALUES (?, ?, ?, ?, ?)',
                [
                    $id,
                    $u['id'],
                    $reason,
                    $description === ''
                        ? null
                        : $description,
                    'pending'
                ]
            );

        } catch (PDOException $e) {

            if ((int)($e->errorInfo[1] ?? 0) === 1062) {
                reply(409, [
                    'message' => 'Anda sudah melaporkan komentar ini'
                ]);
            }

            throw $e;
        }

        reply(201, [
            'message' => 'Laporan berhasil dikirim dan akan ditinjau oleh admin'
        ]);
    }
}

// ==========================================
// LAPORAN BERITA (ARTIKEL)
// ==========================================

if ($action === 'article_reports' && $method === 'POST') {
    $u = requireRole($db, 'member');
    $data = input();

    $articleId = (int)($data['article_id'] ?? $id);
    if ($articleId < 1) {
        reply(422, ['message' => 'ID berita wajib']);
    }

    article($db, $articleId);

    $reason = field($data, 'reason');
    $details = isset($data['details']) ? field($data, 'details') : '';

    $allowedReasons = [
        'Hoaks / Informasi Palsu',
        'Kekerasan / Konten Sadis & Darah',
        'Ujaran Kebencian / SARA',
        'Konten Sensitif / Tidak Pantas',
        'Spam / Clickbait / Penipuan',
        'Pelanggaran Hak Cipta / Plagiarisme',
        'Lainnya',
    ];

    if (!in_array($reason, $allowedReasons, true)) {
        reply(422, ['message' => 'Pilih alasan laporan yang valid']);
    }

    if (mb_strlen($details) > 1000) {
        reply(422, ['message' => 'Detail laporan maksimal 1000 karakter']);
    }

    $existing = query(
        $db,
        'SELECT id FROM article_reports WHERE article_id = ? AND reporter_id = ?',
        [$articleId, $u['id']]
    )->fetch();

    if ($existing) {
        reply(409, ['message' => 'Anda sudah melaporkan berita ini']);
    }

    $detailsValue = $details === '' ? null : $details;

    try {
        query(
            $db,
            'INSERT INTO article_reports (article_id, reporter_id, reason, details, status)
             VALUES (?, ?, ?, ?, ?)',
            [$articleId, $u['id'], $reason, $detailsValue, 'pending']
        );
    } catch (PDOException $e) {
        if ((int)($e->errorInfo[1] ?? 0) === 1062) {
            reply(409, ['message' => 'Anda sudah melaporkan berita ini']);
        }
        throw $e;
    }

    $reportId = (int)$db->lastInsertId();

    reply(201, [
        'message' => 'Laporan berita berhasil dikirim dan akan ditinjau oleh admin',
        'data' => [
            'id' => $reportId,
            'article_id' => $articleId,
            'reason' => $reason,
            'details' => $detailsValue,
            'status' => 'pending',
        ],
    ]);
}

// ==========================================
// LIKE DAN DISLIKE
// ==========================================

if ($action === 'reactions' && $method === 'PUT') {

    $u = requireRole($db, 'member');

    $articleData = article($db, $id);

    $type = field(input(), 'reaction_type');

    if (!in_array(
        $type,
        ['like', 'dislike', 'none'],
        true
    )) {
        reply(422, [
            'message' => 'Reaksi tidak valid'
        ]);
    }

    if ($type === 'none') {

        query($db,
            'DELETE FROM reactions
             WHERE user_id = ?
             AND article_id = ?',
            [$u['id'], $id]
        );

    } else {

        query($db,
            'INSERT INTO reactions
             (user_id, article_id, reaction_type)
             VALUES (?, ?, ?)
             ON DUPLICATE KEY UPDATE reaction_type = ?',
            [$u['id'], $id, $type, $type]
        );

        if ($type === 'like') {
            addNotification(
                $db,
                (int) $articleData['author_id'],
                (int) $u['id'],
                $id,
                'like',
                'menyukai berita "' . $articleData['title'] . '"'
            );
        }
    }

    reply(200, [
        'message' => 'Reaksi diperbarui'
    ]);
}

// ==========================================
// BOOKMARK / BERITA TERSIMPAN
// ==========================================

if ($action === 'bookmarks') {

    $u = requireRole($db, 'member');

    if ($method === 'GET') {

        reply(200, [
            'data' => attachArticleImages(
                $db,
                query($db,
                    articleSelect() .
                    ' JOIN bookmarks b
                      ON b.article_id = a.id
                      WHERE b.user_id = ?
                      ORDER BY a.id DESC',
                    [$u['id']]
                )->fetchAll()
            )
        ]);
    }

    article($db, $id);

    if ($method === 'PUT') {

        query($db,
            'INSERT IGNORE INTO bookmarks
             (user_id, article_id)
             VALUES (?, ?)',
            [$u['id'], $id]
        );

        reply(200, [
            'message' => 'Berita disimpan'
        ]);
    }

    if ($method === 'DELETE') {

        query($db,
            'DELETE FROM bookmarks
             WHERE user_id = ?
             AND article_id = ?',
            [$u['id'], $id]
        );

        reply(200, [
            'message' => 'Bookmark dihapus'
        ]);
    }
}

// ==========================================
// RIWAYAT BACA PENGGUNA
// ==========================================

if ($action === 'history' && $method === 'GET') {

    $u = currentUser($db);

    $rows = query($db,
        "SELECT
            h.article_id,
            a.title,
            COALESCE(a.image_url, '') AS image,
            c.name AS category_name,
            h.read_at
         FROM reading_history h
         JOIN articles a ON a.id = h.article_id
         JOIN categories c ON c.id = a.category_id
         WHERE h.user_id = ?
         ORDER BY h.read_at DESC",
        [$u['id']]
    )->fetchAll();

    foreach ($rows as &$row) {
        $row['article_id'] = (int)$row['article_id'];
    }
    unset($row);

    reply(200, [
        'data' => $rows
    ]);
}

if ($action === 'history_add' && $method === 'POST') {

    $u = currentUser($db);
    $data = input();

    $articleId = (int)($data['article_id'] ?? $id);
    if ($articleId < 1) {
        reply(422, [
            'message' => 'ID berita wajib'
        ]);
    }

    article($db, $articleId);

    query($db,
        'INSERT INTO reading_history (user_id, article_id, read_at)
         VALUES (?, ?, CURRENT_TIMESTAMP)
         ON DUPLICATE KEY UPDATE read_at = CURRENT_TIMESTAMP',
        [$u['id'], $articleId]
    );

    reply(200, [
        'message' => 'Riwayat baca diperbarui'
    ]);
}

if ($action === 'history_clear' && $method === 'POST') {

    $u = currentUser($db);

    query($db,
        'DELETE FROM reading_history WHERE user_id = ?',
        [$u['id']]
    );

    reply(200, [
        'message' => 'Riwayat baca dihapus'
    ]);
}

// ==========================================
// NOTIFIKASI AKTIVITAS PENGGUNA
// ==========================================

if ($action === 'notifications' && $method === 'GET') {

    $u = currentUser($db);

    $rows = query($db,
        "SELECT
            n.id,
            n.article_id,
            n.type,
            n.message,
            n.is_read,
            n.created_at,
            COALESCE(actor.name, 'NewsHub') AS actor_name,
            actor.avatar_url AS actor_avatar
         FROM notifications n
         LEFT JOIN users actor ON actor.id = n.actor_id
         WHERE n.user_id = ?
         ORDER BY n.id DESC
         LIMIT 50",
        [$u['id']]
    )->fetchAll();

    foreach ($rows as &$row) {
        $row['id'] = (int)$row['id'];
        $row['article_id'] = $row['article_id'] === null ? null : (int)$row['article_id'];
        $row['is_read'] = (int)$row['is_read'];
    }
    unset($row);

    reply(200, [
        'data' => $rows
    ]);
}

if ($action === 'notifications_read' && $method === 'POST') {

    $u = currentUser($db);

    query($db,
        'UPDATE notifications
         SET is_read = 1
         WHERE user_id = ? AND is_read = 0',
        [$u['id']]
    );

    reply(200, [
        'message' => 'Notifikasi ditandai dibaca'
    ]);
}
