<?php
function reply(int $status, array $data): never {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function input(): array {
    $b=json_decode(file_get_contents('php://input'),true);
    if(!is_array($b)) reply(400,['message'=>'JSON tidak valid']);
    return $b;
}

function field(array $b,string $k): string {
    return is_string($b[$k]??null)?trim($b[$k]):'';
}

function query(PDO $db,string $sql,array $p=[]): PDOStatement {
    $s=$db->prepare($sql);
    $s->execute($p);
    return $s;
}

function currentUser(PDO $db,bool $optional=false): ?array {
    $token=$_SERVER['HTTP_X_AUTH_TOKEN']??'';
    if($token==='' && $optional) return null;
    if(!preg_match('/^[a-f0-9]{64}$/D',$token)) reply(401,['message'=>'Silakan login']);
    $u=query($db,'SELECT u.id,u.name,u.email,u.role,u.avatar_url FROM users u JOIN sessions s ON s.user_id=u.id WHERE s.token_hash=? AND s.expires_at>NOW()',[hash('sha256',$token)])->fetch();
    if(!$u) reply(401,['message'=>'Sesi tidak valid atau berakhir']);
    return $u;
}

function requireRole(PDO $db,string $role): array {
    $u=currentUser($db);
    if($u['role']!==$role) reply(403,['message'=>'Hak akses ditolak']);
    return $u;
}

function articleSelect(): string {
    return "SELECT a.*,c.name AS category,c.icon AS category_icon,u.name AS author,u.avatar_url AS author_avatar,
      (SELECT COUNT(*) FROM reactions r WHERE r.article_id=a.id AND r.reaction_type='like') AS likes,
      (SELECT COUNT(*) FROM reactions r WHERE r.article_id=a.id AND r.reaction_type='dislike') AS dislikes,
      (SELECT COUNT(*) FROM comments m WHERE m.article_id=a.id) AS comment_count
      FROM articles a JOIN categories c ON c.id=a.category_id JOIN users u ON u.id=a.author_id";
}

function allowedAvatarPresets(): array {
    return [
        'preset:ocean',
        'preset:forest',
        'preset:sunset',
        'preset:royal',
        'preset:berry',
        'preset:gold',
    ];
}

function validateAvatarUrl(string $url): ?string {
    $url=trim($url);
    if($url==='') return null;
    if(in_array($url,allowedAvatarPresets(),true)) return $url;
    return validateImageUrl($url);
}

function validateImageUrl(string $url): string {
    $url=trim($url);
    if($url==='') return '';
    if(strlen($url)>500) reply(422,['message'=>'URL gambar maksimal 500 karakter']);
    if(!filter_var($url,FILTER_VALIDATE_URL) || parse_url($url,PHP_URL_SCHEME)!=='https') reply(422,['message'=>'URL gambar harus HTTPS']);
    return $url;
}

function articleImages(PDO $db,int $articleId,?string $fallback=null): array {
    $rows=query($db,'SELECT image_url FROM article_images WHERE article_id=? ORDER BY sort_order ASC,id ASC',[$articleId])->fetchAll(PDO::FETCH_COLUMN);
    if(!empty($rows)) return array_values(array_map('strval',$rows));
    $cover=trim((string)$fallback);
    return $cover===''?[]:[$cover];
}

function attachArticleImages(PDO $db,array $articles): array {
    if(empty($articles)) return [];
    $ids=array_values(array_unique(array_map(fn($a)=>(int)$a['id'],$articles)));
    $placeholders=implode(',',array_fill(0,count($ids),'?'));
    $rows=query($db,"SELECT article_id,image_url FROM article_images WHERE article_id IN ($placeholders) ORDER BY article_id ASC,sort_order ASC,id ASC",$ids)->fetchAll();

    $map=[];
    foreach($rows as $r) {
        $map[(int)$r['article_id']][]=(string)$r['image_url'];
    }

    foreach($articles as &$a) {
        $aid=(int)$a['id'];
        if(!empty($map[$aid])) {
            $a['images']=$map[$aid];
        } else {
            $cover=trim((string)($a['image_url']??''));
            $a['images']=$cover===''?[]:[$cover];
        }
    }
    unset($a);
    return $articles;
}

function syncArticleImages(PDO $db,int $articleId,array $images): void {
    query($db,'DELETE FROM article_images WHERE article_id=?',[$articleId]);
    foreach(array_values($images) as $idx=>$url) {
        query($db,'INSERT INTO article_images(article_id,image_url,sort_order) VALUES(?,?,?)',[$articleId,$url,$idx]);
    }
}

function article(PDO $db,int $id): array {
    $a=query($db,articleSelect().' WHERE a.id=?',[$id])->fetch();
    if(!$a) reply(404,['message'=>'Berita tidak ditemukan']);
    $a['images']=articleImages($db,$id,$a['image_url']??null);
    return $a;
}

function articleFields(PDO $db,array $b): array {
    $title=field($b,'title');
    $content=field($b,'content');
    $cat=(int)($b['category_id']??0);

    if(mb_strlen($title)<5 || mb_strlen($title)>180 || mb_strlen($content)<20 || mb_strlen($content)>20000) reply(422,['message'=>'Judul 5–180 dan isi 20–20000 karakter']);

    if(!query($db,'SELECT id FROM categories WHERE id=?',[$cat])->fetch()) reply(422,['message'=>'Kategori tidak valid']);

    $imagesProvided=array_key_exists('images',$b);
    $images=[];

    if($imagesProvided) {
        if(!is_array($b['images'])) reply(422,['message'=>'Daftar gambar tidak valid']);
        foreach($b['images'] as $item) {
            if(!is_string($item)) reply(422,['message'=>'Setiap URL gambar harus berupa teks']);
            $url=validateImageUrl($item);
            if($url!=='') $images[]=$url;
        }
        $coverImage=$images[0]??null;
    } else {
        $image=validateImageUrl(field($b,'image_url'));
        $coverImage=$image===''?null:$image;
    }

    return [$cat,$title,$content,$coverImage,$imagesProvided,$images];
}

function addNotification(PDO $db,int $userId,?int $actorId,?int $articleId,string $type,string $message): void {
    if($userId<1 || ($actorId!==null && $userId===$actorId)) return;

    $cleanMessage=mb_substr(trim($message),0,255);
    if($cleanMessage==='') return;

    query(
        $db,
        'INSERT INTO notifications(user_id,actor_id,article_id,type,message) VALUES(?,?,?,?,?)',
        [$userId,$actorId,$articleId,$type,$cleanMessage]
    );
}