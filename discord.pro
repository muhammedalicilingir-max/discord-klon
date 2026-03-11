<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Discord Pro - Web Edition</title>
    <script src="https://www.gstatic.com/firebasejs/9.15.0/firebase-app-compat.js"></script>
    <script src="https://www.gstatic.com/firebasejs/9.15.0/firebase-database-compat.js"></script>
    <style>
        :root { --bg-darkest: #1e1f22; --bg-dark: #2b2d31; --bg-main: #313338; --discord-blue: #5865f2; --text: #dbdee1; --success: #23a55a; }
        body { margin: 0; font-family: sans-serif; background: var(--bg-darkest); color: var(--text); height: 100vh; display: flex; overflow: hidden; }
        
        /* Auth */
        #auth { position: fixed; inset: 0; background: var(--bg-darkest); z-index: 9999; display: flex; justify-content: center; align-items: center; }
        .card { background: var(--bg-dark); padding: 30px; border-radius: 8px; width: 350px; text-align: center; }
        input { width: 100%; padding: 10px; margin: 10px 0; border-radius: 4px; border: none; background: #1e1f22; color: white; box-sizing: border-box; }
        .btn { width: 100%; padding: 12px; background: var(--discord-blue); color: white; border: none; border-radius: 4px; cursor: pointer; font-weight: bold; }
        
        /* App Layout */
        #app { display: none; width: 100%; height: 100%; flex-direction: row; }
        #sidebar { width: 240px; background: var(--bg-dark); display: flex; flex-direction: column; }
        #chat { flex: 1; display: flex; flex-direction: column; background: var(--bg-main); }
        #messages { flex: 1; overflow-y: auto; padding: 20px; }
        
        /* Mesaj Stili */
        .msg { display: flex; gap: 15px; margin-bottom: 20px; }
        .avatar { width: 40px; height: 40px; border-radius: 50%; background: var(--discord-blue); display: flex; align-items: center; justify-content: center; font-weight: bold; }
        .img-msg { max-width: 300px; border-radius: 8px; margin-top: 10px; cursor: pointer; }
        
        /* Input Alanı */
        #input-area { padding: 20px; display: flex; gap: 10px; align-items: center; }
        #msg-in { flex: 1; background: #383a40; }
        .upload-btn { background: #404249; padding: 10px; border-radius: 50%; cursor: pointer; font-size: 20px; }
    </style>
</head>
<body>

    <div id="auth">
        <div class="card">
            <h2 id="t">Giriş Yap</h2>
            <input type="text" id="u" placeholder="Kullanıcı Adı">
            <input type="password" id="p" placeholder="Şifre">
            <div id="cp-area" style="display:none"><input type="password" id="cp" placeholder="Şifreyi Onayla"></div>
            <button class="btn" onclick="auth()">Devam Et</button>
            <p onclick="mode()" style="color:#00a8fc; cursor:pointer; font-size:12px; margin-top:15px">Mod Değiştir (Kayıt/Giriş)</p>
        </div>
    </div>

    <div id="app">
        <div id="sidebar">
            <div style="padding:20px; font-weight:bold; border-bottom:1px solid #1e1f22">DİSCORD CLONE</div>
            <div style="padding:15px; color:var(--text)"># genel-sohbet</div>
            <div style="flex:1"></div>
            <div style="padding:15px; background:#232428; display:flex; align-items:center; gap:10px">
                <div id="my-av" class="avatar" style="width:30px; height:30px">?</div>
                <b id="my-n"></b>
            </div>
        </div>
        <div id="chat">
            <div id="messages"></div>
            <div id="input-area">
                <label class="upload-btn">➕<input type="file" id="img-in" hidden accept="image/*" onchange="sendImg(this)"></label>
                <input type="text" id="msg-in" class="auth-input" placeholder="Mesaj gönder...">
            </div>
        </div>
    </div>

    <script>
        const firebaseConfig = { databaseURL: "https://discord-clone-test-default-rtdb.firebaseio.com/" };
        firebase.initializeApp(firebaseConfig);
        const db = firebase.database();
        let user = "", isLogin = true;

        function mode() {
            isLogin = !isLogin;
            document.getElementById('t').innerText = isLogin ? "Giriş Yap" : "Kayıt Ol";
            document.getElementById('cp-area').style.display = isLogin ? "none" : "block";
        }

        function auth() {
            const u = document.getElementById('u').value.trim();
            const p = document.getElementById('p').value;
            const cp = document.getElementById('cp').value;
            if(!u || !p) return alert("Boş bırakma!");
            
            if(!isLogin) {
                if(p !== cp) return alert("Şifreler uymuyor!");
                localStorage.setItem("db_"+u, p);
                alert("Kayıt tamam, şimdi giriş yap!");
                mode();
            } else {
                if(localStorage.getItem("db_"+u) === p) {
                    user = u;
                    document.getElementById('auth').style.display = "none";
                    document.getElementById('app').style.display = "flex";
                    document.getElementById('my-n').innerText = u;
                    document.getElementById('my-av').innerText = u[0].toUpperCase();
                    db.ref("global_v4").limitToLast(50).on("child_added", s => render(s.val()));
                } else alert("Hatalı giriş!");
            }
        }

        document.getElementById('msg-in').onkeypress = e => {
            if(e.key === 'Enter' && e.target.value) {
                db.ref("global_v4").push({ u: user, t: e.target.value, type: 'text' });
                e.target.value = "";
            }
        };

        function sendImg(el) {
            const reader = new FileReader();
            reader.onload = e => db.ref("global_v4").push({ u: user, t: e.target.result, type: 'img' });
            reader.readAsDataURL(el.files[0]);
        }

        function render(d) {
            const m = document.getElementById('messages');
            const content = d.type === 'img' ? <img src="${d.t}" class="img-msg"> : <div style="margin-top:5px">${d.t}</div>;
            m.innerHTML += <div class="msg"><div class="avatar">${d.u[0].toUpperCase()}</div><div><b>${d.u}</b>${content}</div></div>;
            m.scrollTop = m.scrollHeight;
        }
    </script>
</body>
</html>
