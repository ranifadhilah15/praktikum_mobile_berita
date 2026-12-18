<?php

// ==========================================
// KOMENTAR BERITA
// ==========================================

if ($action === 'comments') {

    if ($method === 'GET') {
        article($db, $id);

        reply(200, [
            'data' => query($db,
                'SELECT m.*, u.name
                 FROM comments m
                 JOIN users u ON m.user_id = u.id
                 WHERE m.article_id = ?
                 ORDER BY m.id DESC',
                [$id]
            )->fetchAll()
        ]);
    }

    if ($method === 'POST') {
        $u = requireRole($db, 'member');

        article($db, $id);

        $text = field(input(), 'comment');

        if (mb_strlen($text) < 1 || mb_strlen($text) > 1000) {
            reply(422, [
                'message' => 'Komentar 1–1000 karakter'
            ]);
        }

        query($db,
            'INSERT INTO comments
             (user_id, article_id, comment)
             VALUES (?, ?, ?)',
            [$u['id'], $id, $text]
        );

        reply(201, [
            'message' => 'Komentar dikirim'
        ]);
    }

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

        if (
            $u['role'] !== 'admin' &&
            (int)$u['id'] !== (int)$m['user_id']
        ) {
            reply(403, [
                'message' => 'Bukan komentar Anda'
            ]);
        }

        query($db,
            'DELETE FROM comments WHERE id = ?',
            [$id]
        );

        reply(200, [
            'message' => 'Komentar dihapus'
        ]);
    }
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
// LIKE DAN DISLIKE
// ==========================================

if ($action === 'reactions' && $method === 'PUT') {

    $u = requireRole($db, 'member');

    article($db, $id);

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
            'data' => query($db,
                articleSelect() .
                ' JOIN bookmarks b
                  ON b.article_id = a.id
                  WHERE b.user_id = ?
                  ORDER BY a.id DESC',
                [$u['id']]
            )->fetchAll()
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