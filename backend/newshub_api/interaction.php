<?php
if($action==='comments') {
    if($method==='GET') {
        article($db,$id);

        $u=currentUser($db,true);
        $memberId=($u && $u['role']==='member')?(int)$u['id']:0;

        $rows=query($db,
            'SELECT m.*,u.name,
                (SELECT COUNT(*) FROM comment_likes cl WHERE cl.comment_id=m.id) AS like_count,
                EXISTS(SELECT 1 FROM comment_likes cl2 WHERE cl2.comment_id=m.id AND cl2.user_id=?) AS liked_by_me
             FROM comments m
             JOIN users u ON m.user_id=u.id
             WHERE m.article_id=?
             ORDER BY m.id DESC',
            [$memberId,$id])->fetchAll();

        foreach($rows as &$row) {
            $row['like_count']=(int)$row['like_count'];
            $row['liked_by_me']=$memberId>0 && (bool)$row['liked_by_me'];
        }
        unset($row);

        reply(200,['data'=>$rows]);
    }

    if($method==='POST') {
        $u=requireRole($db,'member');
        article($db,$id);
        $text=field(input(),'comment');

        if(mb_strlen($text)<1 || mb_strlen($text)>1000)
            reply(422,['message'=>'Komentar 1–1000 karakter']);

        query($db,
            'INSERT INTO comments(user_id,article_id,comment) VALUES(?,?,?)',
            [$u['id'],$id,$text]);

        reply(201,['message'=>'Komentar dikirim']);
    }

    if($method==='DELETE') {
        // ID di sini adalah ID komentar, bukan ID artikel.
        $u=currentUser($db);

        $m=query($db,
            'SELECT user_id FROM comments WHERE id=?',
            [$id])->fetch();

        if(!$m)
            reply(404,['message'=>'Komentar tidak ditemukan']);

        if($u['role']!=='admin' && (int)$u['id']!==(int)$m['user_id'])
            reply(403,['message'=>'Bukan komentar Anda']);

        query($db,
            'DELETE FROM comments WHERE id=?',
            [$id]);

        reply(200,['message'=>'Komentar dihapus']);
    }
}

if($action==='comment_likes' && ($method==='PUT' || $method==='POST')) {
    $u=requireRole($db,'member');

    if($id<1 || !query($db,'SELECT id FROM comments WHERE id=?',[$id])->fetch())
        reply(404,['message'=>'Komentar tidak ditemukan']);

    $exists=query($db,
        'SELECT 1 FROM comment_likes WHERE user_id=? AND comment_id=?',
        [$u['id'],$id])->fetchColumn();

    if($exists) {
        query($db,
            'DELETE FROM comment_likes WHERE user_id=? AND comment_id=?',
            [$u['id'],$id]);
        $liked=false;
    } else {
        query($db,
            'INSERT IGNORE INTO comment_likes(user_id,comment_id) VALUES(?,?)',
            [$u['id'],$id]);
        $liked=true;
    }

    $likeCount=(int)query($db,
        'SELECT COUNT(*) FROM comment_likes WHERE comment_id=?',
        [$id])->fetchColumn();

    reply(200,[
        'message'=>$liked?'Komentar disukai':'Like komentar dibatalkan',
        'liked'=>$liked,
        'like_count'=>$likeCount,
    ]);
}

if($action==='reactions' && $method==='PUT') {
    $u=requireRole($db,'member');
    article($db,$id);
    $type=field(input(),'reaction_type');

    if(!in_array($type,['like','dislike','none'],true))
        reply(422,['message'=>'Reaksi tidak valid']);

    if($type==='none')
        query($db,
            'DELETE FROM reactions WHERE user_id=? AND article_id=?',
            [$u['id'],$id]);
    else
        query($db,
            'INSERT INTO reactions(user_id,article_id,reaction_type) VALUES(?,?,?) ON DUPLICATE KEY UPDATE reaction_type=?',
            [$u['id'],$id,$type,$type]);

    reply(200,['message'=>'Reaksi diperbarui']);
}

if($action==='bookmarks') {
    $u=requireRole($db,'member');

    if($method==='GET')
        reply(200,['data'=>attachArticleImages($db,query($db,
            articleSelect().' JOIN bookmarks b ON b.article_id=a.id WHERE b.user_id=? ORDER BY a.id DESC',
            [$u['id']])->fetchAll())]);

    article($db,$id);

    if($method==='PUT') {
        query($db,
            'INSERT IGNORE INTO bookmarks(user_id,article_id) VALUES(?,?)',
            [$u['id'],$id]);

        reply(200,['message'=>'Berita disimpan']);
    }

    if($method==='DELETE') {
        query($db,
            'DELETE FROM bookmarks WHERE user_id=? AND article_id=?',
            [$u['id'],$id]);

        reply(200,['message'=>'Bookmark dihapus']);
    }
}