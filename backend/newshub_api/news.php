<?php

// ==========================================
// PENCATATAN TAYANGAN BERITA
// ==========================================

if ($action === 'article_view' && $method === 'POST') {

    if ($id < 1) {
        reply(422, [
            'message' => 'ID berita wajib'
        ]);
    }

    article($db, $id);

    $u = currentUser($db, true);

    // Tayangan admin tidak dihitung
    if (!$u || $u['role'] !== 'admin') {

        query(
            $db,
            'UPDATE articles
             SET views = views + 1,
                 updated_at = updated_at
             WHERE id=?',
            [$id]
        );
    }

    $views = (int) query(
        $db,
        'SELECT views FROM articles WHERE id=?',
        [$id]
    )->fetchColumn();

    reply(200, [
        'message' => 'Tayangan berita berhasil diproses',
        'data' => [
            'article_id' => $id,
            'views' => $views
        ]
    ]);
}

// ==========================================
// BERITA
// ==========================================

if ($action === 'articles') {

    if ($method === 'GET') {

        // Detail berita
        if ($id > 0) {

            $a = article($db, $id);
            $u = currentUser($db, true);

            // Menampilkan jumlah tayangan
            $a['views'] = (int) query(
                $db,
                'SELECT views FROM articles WHERE id=?',
                [$id]
            )->fetchColumn();

            $a['my_reaction'] = null;
            $a['bookmarked'] = false;

            if ($u && $u['role'] === 'member') {

                $a['my_reaction'] = query(
                    $db,
                    'SELECT reaction_type FROM reactions
                     WHERE user_id=? AND article_id=?',
                    [$u['id'], $id]
                )->fetchColumn() ?: null;

                $a['bookmarked'] = (bool) query(
                    $db,
                    'SELECT 1 FROM bookmarks
                     WHERE user_id=? AND article_id=?',
                    [$u['id'], $id]
                )->fetchColumn();
            }

            reply(200, ['data' => $a]);
        }

        // SEARCH BERITA
        $search = trim($_GET['search'] ?? '');

        // FILTER KATEGORI
        $categoryId = (int) ($_GET['category_id'] ?? 0);

        // SORTING BERITA
        $sort = $_GET['sort'] ?? 'newest';

        // PAGINATION
        $page = max(1, (int) ($_GET['page'] ?? 1));

        $limit = max(
            1,
            min(100, (int) ($_GET['limit'] ?? 2))
        );

        $usePagination =
            isset($_GET['page']) || isset($_GET['limit']);

        $where = [];
        $params = [];

        if ($search !== '') {
            $where[] = 'a.title LIKE ?';
            $params[] = '%' . $search . '%';
        }

        if ($categoryId > 0) {
            $where[] = 'a.category_id = ?';
            $params[] = $categoryId;
        }

        $whereSql = !empty($where)
            ? ' WHERE ' . implode(' AND ', $where)
            : '';

        // Menghitung jumlah berita
        $total = (int) query(
            $db,
            'SELECT COUNT(*) FROM articles a' . $whereSql,
            $params
        )->fetchColumn();

        $totalPages = $usePagination
            ? (int) ceil($total / $limit)
            : ($total > 0 ? 1 : 0);

        $page = $usePagination
            ? min($page, max(1, $totalPages))
            : 1;

        $offset = ($page - 1) * $limit;

        $sql = articleSelect() . $whereSql;

        if ($sort === 'oldest') {

            $sql .= ' ORDER BY a.created_at ASC, a.id ASC';

        } else {

            $sql .= ' ORDER BY a.created_at DESC, a.id DESC';
        }

        // Membatasi jumlah berita per halaman
        if ($usePagination) {
            $sql .= " LIMIT $limit OFFSET $offset";
        }

        // Menampilkan multi-gambar berita
        $articles = attachArticleImages(
            $db,
            query(
                $db,
                $sql,
                $params
            )->fetchAll()
        );

        reply(200, [
            'data' => $articles,
            'pagination' => [
                'page' => $page,
                'limit' => $usePagination ? $limit : $total,
                'total' => $total,
                'total_pages' => $totalPages,
                'has_next' => $usePagination &&
                              $page < $totalPages,
                'has_previous' => $usePagination &&
                                  $page > 1
            ]
        ]);
    }

    // ==========================================
    // CRUD BERITA ADMIN
    // ==========================================

    $u = requireRole($db, 'admin');

    if ($method === 'POST') {

        [
            $cat,
            $title,
            $content,
            $coverImage,
            $imagesProvided,
            $images
        ] = articleFields($db, input());

        $db->beginTransaction();

        try {

            query(
                $db,
                'INSERT INTO articles
                 (category_id, title, content, image_url, author_id)
                 VALUES (?, ?, ?, ?, ?)',
                [
                    $cat,
                    $title,
                    $content,
                    $coverImage,
                    $u['id']
                ]
            );

            $newId = (int) $db->lastInsertId();

            if ($imagesProvided) {

                syncArticleImages($db, $newId, $images);

            } elseif ($coverImage !== null) {

                syncArticleImages(
                    $db,
                    $newId,
                    [$coverImage]
                );
            }

            $db->commit();

        } catch (Throwable $e) {

            if ($db->inTransaction()) {
                $db->rollBack();
            }

            throw $e;
        }

        // Notifikasi berita baru kepada member
        $memberIds = query(
            $db,
            "SELECT id FROM users WHERE role = 'member'"
        )->fetchAll(PDO::FETCH_COLUMN);

        foreach ($memberIds as $memberId) {

            addNotification(
                $db,
                (int) $memberId,
                (int) $u['id'],
                $newId,
                'article',
                'menerbitkan berita baru: "' . $title . '"'
            );
        }

        reply(201, [
            'data' => article($db, $newId)
        ]);
    }

    if ($id < 1) {
        reply(422, [
            'message' => 'ID berita wajib'
        ]);
    }

    article($db, $id);

    if ($method === 'PUT') {

        [
            $cat,
            $title,
            $content,
            $coverImage,
            $imagesProvided,
            $images
        ] = articleFields($db, input());

        $db->beginTransaction();

        try {

            query(
                $db,
                'UPDATE articles
                 SET category_id=?, title=?, content=?, image_url=?
                 WHERE id=?',
                [
                    $cat,
                    $title,
                    $content,
                    $coverImage,
                    $id
                ]
            );

            if ($imagesProvided) {

                syncArticleImages(
                    $db,
                    $id,
                    $images
                );

            } else {

                $existing = articleImages($db, $id);

                if ($coverImage === null) {

                    syncArticleImages($db, $id, []);

                } elseif (
                    count($existing) <= 1 ||
                    ($existing[0] ?? null) !== $coverImage
                ) {

                    syncArticleImages(
                        $db,
                        $id,
                        [$coverImage]
                    );
                }
            }

            $db->commit();

        } catch (Throwable $e) {

            if ($db->inTransaction()) {
                $db->rollBack();
            }

            throw $e;
        }

        reply(200, [
            'data' => article($db, $id)
        ]);
    }

    if ($method === 'DELETE') {

        query(
            $db,
            'DELETE FROM articles WHERE id=?',
            [$id]
        );

        reply(200, [
            'message' => 'Berita dihapus'
        ]);
    }
}

// ==========================================
// CRUD KATEGORI DAN PILIHAN IKON
// ==========================================

if ($action === 'categories') {

    // Menampilkan daftar kategori beserta ikon
    if ($method === 'GET') {

        reply(200, [
            'data' => query(
                $db,
                'SELECT id, name, icon
                 FROM categories
                 ORDER BY name'
            )->fetchAll()
        ]);
    }

    // Hanya admin yang dapat mengelola kategori
    requireRole($db, 'admin');

    // ======================================
    // TAMBAH DAN EDIT KATEGORI
    // ======================================

    if ($method === 'POST' || $method === 'PUT') {

        $data = input();

        $name = field($data, 'name');

        // Daftar ikon yang tersedia
        $allowedIcons = [
            'business',
            'lifestyle',
            'health',
            'sports',
            'education',
            'technology',
            'world',
            'entertainment',
            'food',
            'travel',
            'environment',
            'general',
            'politics',
            'science',
            'automotive',
            'finance',
            'fashion',
            'culture',
            'music',
            'gaming',
            'religion',
            'shopping',
            'security',
            'community'
        ];

        // Validasi nama kategori
        if (
            mb_strlen($name) < 2 ||
            mb_strlen($name) > 60
        ) {

            reply(422, [
                'message' => 'Nama kategori 2–60 karakter'
            ]);
        }

        $existingCategory = null;

        // Memastikan kategori tersedia saat edit
        if ($method === 'PUT') {

            $existingCategory = query(
                $db,
                'SELECT id, name, icon
                 FROM categories
                 WHERE id=?',
                [$id]
            )->fetch();

            if (!$existingCategory) {

                reply(404, [
                    'message' => 'Kategori tidak ditemukan'
                ]);
            }
        }

        // Mengambil ikon yang dipilih admin
        if (array_key_exists('icon', $data)) {

            if (!is_string($data['icon'])) {

                reply(422, [
                    'message' => 'Ikon kategori tidak valid'
                ]);
            }

            $icon = trim($data['icon']);

            if (!in_array($icon, $allowedIcons, true)) {

                reply(422, [
                    'message' => 'Pilih ikon kategori yang tersedia'
                ]);
            }

        } elseif ($method === 'PUT') {

            // Mempertahankan ikon lama jika tidak diubah
            $icon = $existingCategory['icon'];

        } else {

            // Ikon default untuk kategori baru
            $icon = 'general';
        }

        try {

            // Menambahkan kategori baru
            if ($method === 'POST') {

                query(
                    $db,
                    'INSERT INTO categories
                     (name, icon)
                     VALUES (?, ?)',
                    [$name, $icon]
                );

            } else {

                // Memperbarui nama dan ikon kategori
                query(
                    $db,
                    'UPDATE categories
                     SET name=?, icon=?
                     WHERE id=?',
                    [$name, $icon, $id]
                );
            }

        } catch (PDOException $e) {

            if (($e->errorInfo[1] ?? 0) == 1062) {

                reply(409, [
                    'message' => 'Kategori sudah ada'
                ]);
            }

            throw $e;
        }

        reply(
            $method === 'POST' ? 201 : 200,
            [
                'message' => 'Kategori berhasil disimpan',
                'data' => [
                    'id' => $method === 'POST'
                        ? (int) $db->lastInsertId()
                        : $id,
                    'name' => $name,
                    'icon' => $icon
                ]
            ]
        );
    }

    // ======================================
    // HAPUS KATEGORI
    // ======================================

    if ($method === 'DELETE') {

        try {

            $s = query(
                $db,
                'DELETE FROM categories WHERE id=?',
                [$id]
            );

        } catch (PDOException $e) {

            if (($e->errorInfo[1] ?? 0) == 1451) {

                reply(409, [
                    'message' => 'Kategori masih dipakai berita'
                ]);
            }

            throw $e;
        }

        if (!$s->rowCount()) {

            reply(404, [
                'message' => 'Kategori tidak ditemukan'
            ]);
        }

        reply(200, [
            'message' => 'Kategori dihapus'
        ]);
    }
}