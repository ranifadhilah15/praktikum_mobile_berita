<?php
function verifyConfirmPassword(array $b,string $pw): void {
    if(!array_key_exists('confirm_password',$b)) return;
    $confirmPw=is_string($b['confirm_password'])?$b['confirm_password']:'';
    if(!hash_equals($pw,$confirmPw))
        reply(422,['message'=>'Konfirmasi password tidak cocok']);
}

if($action==='register' && $method==='POST') {
    $b=input();
    $name=field($b,'name');
    $email=strtolower(field($b,'email'));
    $pw=is_string($b['password']??null)?$b['password']:'';

    if(mb_strlen($name)<2 || mb_strlen($name)>100 || strlen($email)>190 || !filter_var($email,FILTER_VALIDATE_EMAIL) || strlen($pw)<8 || strlen($pw)>72)
        reply(422,['message'=>'Nama 2–100 karakter, email valid, password 8–72 byte']);

    verifyConfirmPassword($b,$pw);

    $avatar=array_key_exists('avatar_url',$b)
        ? validateAvatarUrl(field($b,'avatar_url'))
        : null;

    try {
        query($db,"INSERT INTO users(name,email,password_hash,role,avatar_url) VALUES(?,?,?,'member',?)",
        [$name,$email,password_hash($pw,PASSWORD_DEFAULT),$avatar]);
    }
    catch(PDOException $e){
        if(($e->errorInfo[1]??0)==1062)
            reply(409,['message'=>'Email sudah terdaftar']);
        throw $e;
    }

    reply(201,['message'=>'Registrasi member berhasil']);
}

if($action==='login' && $method==='POST') {
    $b=input();
    $pw=is_string($b['password']??null)?$b['password']:'';

    verifyConfirmPassword($b,$pw);

    $u=query($db,'SELECT id,name,email,password_hash,role,avatar_url FROM users WHERE email=?',
    [strtolower(field($b,'email'))])->fetch();

    if(!$u || !password_verify($pw,$u['password_hash']))
        reply(401,['message'=>'Email atau password salah']);

    $token=bin2hex(random_bytes(32));

    query($db,'INSERT INTO sessions(token_hash,user_id,expires_at) VALUES(?,?,DATE_ADD(NOW(),INTERVAL 7 DAY))',
    [hash('sha256',$token),$u['id']]);

    unset($u['password_hash']);

    reply(200,['token'=>$token,'user'=>$u]);
}

if($action==='logout' && $method==='POST') {
    currentUser($db);

    query($db,'DELETE FROM sessions WHERE token_hash=?',
    [hash('sha256',$_SERVER['HTTP_X_AUTH_TOKEN'])]);

    reply(200,['message'=>'Logout berhasil']);
}

if($action==='profile' && $method==='GET')
    reply(200,['data'=>currentUser($db)]);

if($action==='profile' && $method==='PUT') {
    $u=currentUser($db);
    $b=input();

    $name=array_key_exists('name',$b)?field($b,'name'):(string)$u['name'];
    if(mb_strlen($name)<2 || mb_strlen($name)>100)
        reply(422,['message'=>'Nama 2–100 karakter']);

    $avatar=array_key_exists('avatar_url',$b)
        ? validateAvatarUrl(field($b,'avatar_url'))
        : ($u['avatar_url']??null);

    query($db,'UPDATE users SET name=?,avatar_url=? WHERE id=?',
    [$name,$avatar,$u['id']]);

    $u['name']=$name;
    $u['avatar_url']=$avatar;

    reply(200,['data'=>$u]);
}