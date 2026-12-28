.pragma library

const languageDefinitions = [
    { code: "en", text: "English" },
    { code: "tr", text: "Türkçe" },
    { code: "ru", text: "Русский" },
    { code: "es", text: "Español" },
    { code: "id", text: "Bahasa Indonesia" },
    { code: "de", text: "Deutsch" },
    { code: "fr", text: "Français" },
    { code: "pt", text: "Português" },
    { code: "zh", text: "中文" },
    { code: "ja", text: "日本語" },
    { code: "hi", text: "हिन्दी" }
]

const turkish = {
    "Markdown preview": "Markdown önizleme",
    "Edit note text": "Not metnini düzenle",
    "Find in note": "Notta ara",
    "Previous match": "Önceki eşleşme",
    "Next match": "Sonraki eşleşme",
    "Close search": "Aramayı kapat",
    "No matches": "Eşleşme yok",
    "Note title": "Not başlığı",
    "Save title": "Başlığı kaydet",
    "Use system text size": "Sistem yazı boyutunu kullan",
    "Appearance and Language": "Görünüm ve Dil",
    "Language": "Dil",
    "System language": "Sistem dili",
    "Settings": "Ayarlar",
    "Saved": "Kaydedildi",
    "Could not save": "Kaydedilemedi",
    "Show notes": "Notları göster",
    "Quit": "Çıkış",
    "System": "Sistem",
    "Use system font": "Sistem yazı tipini kullan",
    "words": "kelime",
    "chars": "karakter",
    "Format & Paper:": "Biçim ve kâğıt:",
    "Plain Text": "Düz metin",
    "Ruled": "Çizgili",
    "Plain Paper": "Çizgisiz",
    "Dock edge:": "Ekran kenarı:",
    "Idle display mode:": "Boştayken görünüm:",
    "Hidden (Hover)": "Gizli (Hover)",
    "Dots": "Noktalar",
    "Always open": "Açık",
    "Editing:": "Düzenleme:",
    "Restore": "Geri yükle",
    "Formatted editing (may change text layout)": "Biçimlendirme araçları (satır düzenini değiştirebilir)",
    "Keep off to preserve pasted lines and spaces.": "Yapıştırılan satır ve boşlukları korumak için kapalı bırakın.",
    "Strikethrough": "Üstü çizili",
    "notes": "not",
    "NEW NOTE": "YENİ NOT",
    "New note": "Yeni not",
    "Archive": "Arşiv",
    "No archived notes": "Arşivlenmiş not yok",
    "saved here": "burada saklanıyor",
    "Clear archive": "Arşivi temizle",
    "Clear archive?": "Arşiv temizlensin mi?",
    "All archived notes will be deleted permanently.": "Arşivdeki tüm notlar kalıcı olarak silinecek.",
    "Cancel": "Vazgeç",
    "Restore and open": "Geri yükle ve aç",
    "Delete permanently": "Kalıcı olarak sil",
    "Nothing in archive": "Arşiv boş",
    "Archived notes can be restored here.": "Arşivlenen notları buradan geri yükleyebilirsiniz.",
    "Close archive": "Arşivi kapat",
    "Welcome to Hide Notes": "Hide Notes’a hoş geldiniz",
    "Hover the edge tab to open your notes.": "Notlarınızı açmak için kenardaki sekmenin üzerine gelin.",
    "Untitled note": "Başlıksız not",
    "Start writing…": "Yazmaya başlayın…",
    "Saved · just now": "Kaydedildi · az önce",
    "Saving…": "Kaydediliyor…",
    "Bold": "Kalın",
    "Italic": "İtalik",
    "Checklist": "Kontrol listesi",
    "Quote": "Alıntı",
    "Collapse note": "Notu küçült",
    "Toggle ruled paper": "Çizgili kâğıdı aç/kapat",
    "Archive note": "Notu arşivle",
    "Open archive": "Arşivi aç",
    "Archived": "Arşivlendi",
    "Undo": "Geri al",
    "Undo archive": "Arşivlemeyi geri al",
    "Date unavailable": "Tarih yok",
    "Appearance": "Görünüm",
    "Interface": "Arayüz",
    "Language:": "Dil:",
    "Typography": "Yazı biçimi",
    "Font source:": "Yazı tipi kaynağı:",
    "Use Plasma system font": "Plasma sistem yazı tipini kullan",
    "Family:": "Yazı tipi:",
    "Choose note typeface": "Not yazı tipini seç",
    "Choose typeface": "Yazı tipi seç",
    "Text size:": "Yazı boyutu:",
    "Current:": "Geçerli:",
    "System size ": "Sistem boyutu ",
    " pt is used with a ": " punto, en az ",
    " px minimum.": " piksel olarak kullanılır.",
    "Appearance style": "Görünüm tarzı",
    "Style:": "Tarz:",
    "Icons:": "Simgeler:",
    "Use Plasma icon theme": "Plasma simge temasını kullan",
    "Experimental: replaces bundled Phosphor vectors with the active Plasma icon theme.": "Deneysel: Phosphor simgelerini etkin Plasma simge temasıyla değiştirir.",
    "Edge:": "Ekran kenarı:",
    "Right": "Sağ",
    "Left": "Sol",
    "Top": "Üst",
    "Bottom": "Alt",
    "Sticks:": "Sekmeler:",
    "Show note titles": "Not başlıklarını göster",
    "While idle:": "Boştayken:",
    "Traffic light": "Renkli gösterge",
    "Always show sticks": "Sekmeleri her zaman göster",
    "Hidden until hover": "Üzerine gelene kadar gizle",
    "Fixed note size": "Sabit not boyutu",
    "Width:": "Genişlik:",
    "Height:": "Yükseklik:",
    "Keep archived notes:": "Arşivde saklama süresi:",
    "Forever": "Süresiz",
    "30 minutes": "30 dakika",
    "1 day": "1 gün",
    "7 days": "7 gün",
    "30 days": "30 gün",
    "Colours": "Renkler",
    "Palette:": "Palet:",
    "The first colour is the permanent default. Select a swatch to adjust it manually, reorder or remove it.": "İlk renk varsayılandır ve silinemez. Herhangi bir rengi seçip elle ayarlayabilir, sıralayabilir veya silebilirsiniz.",
    "Select colour ": "Renk seç: ",
    "Add colour": "Renk ekle",
    "Edit": "Düzenle",
    "Edit selected colour": "Seçili rengi düzenle",
    "Move colour left": "Rengi sola taşı",
    "Move colour right": "Rengi sağa taşı",
    "Remove selected colour": "Seçili rengi kaldır",
    "Choose colour": "Renk seç",
    "Toggle task: ": "Görevi işaretle: ",
    "Adaptive": "Uyumlu",
    "Custom colour:": "Özel renk:",
    "Custom colour": "Özel renk",
    "Pick custom colour": "Elle renk seç",
    "Add HEX / RGB": "HEX / RGB ekle",
    "Add to palette": "Palete ekle",
    "Apply to swatch": "Seçili renge uygula",
    "System picker…": "Sistem seçici…",
    "Enter #RRGGBB or rgb(0, 0, 0).": "#RRGGBB veya rgb(0, 0, 0) girin.",
    "Black": "Siyah",
    "Use system background": "Sistem arka planını kullan",
    "Ink:": "Yazı rengi:",
    "Auto": "Otomatik",
    "Dark": "Koyu",
    "Light": "Açık",
    "Done": "Tamam"
}

const translations = {
    "Markdown preview": { ru: "Предпросмотр Markdown", es: "Vista previa de Markdown", id: "Pratinjau Markdown", de: "Markdown-Vorschau", fr: "Aperçu Markdown", pt: "Pré-visualizar Markdown", zh: "Markdown 预览", ja: "Markdown プレビュー", hi: "Markdown पूर्वावलोकन" },
    "Edit note text": { ru: "Редактировать текст заметки", es: "Editar texto de la nota", id: "Edit teks catatan", de: "Notiztext bearbeiten", fr: "Modifier le texte de la note", pt: "Editar o texto da nota", zh: "编辑笔记文本", ja: "メモの本文を編集", hi: "नोट का पाठ संपादित करें" },
    "Find in note": { ru: "Найти в заметке", es: "Buscar en la nota", id: "Cari dalam catatan", de: "In Notiz suchen", fr: "Rechercher dans la note", pt: "Buscar na nota", zh: "在笔记中查找", ja: "メモ内を検索", hi: "नोट में खोजें" },
    "Previous match": { ru: "Предыдущее совпадение", es: "Coincidencia anterior", id: "Hasil sebelumnya", de: "Vorheriger Treffer", fr: "Résultat précédent", pt: "Resultado anterior", zh: "上一个匹配项", ja: "前の一致", hi: "पिछला मिलान" },
    "Next match": { ru: "Следующее совпадение", es: "Siguiente coincidencia", id: "Hasil berikutnya", de: "Nächster Treffer", fr: "Résultat suivant", pt: "Próximo resultado", zh: "下一个匹配项", ja: "次の一致", hi: "अगला मिलान" },
    "Close search": { ru: "Закрыть поиск", es: "Cerrar búsqueda", id: "Tutup pencarian", de: "Suche schließen", fr: "Fermer la recherche", pt: "Fechar busca", zh: "关闭搜索", ja: "検索を閉じる", hi: "खोज बंद करें" },
    "No matches": { ru: "Нет совпадений", es: "No hay coincidencias", id: "Tidak ada hasil", de: "Keine Treffer", fr: "Aucun résultat", pt: "Nenhum resultado", zh: "没有匹配项", ja: "一致なし", hi: "कोई मिलान नहीं" },
    "Note title": { ru: "Заголовок заметки", es: "Título de la nota", id: "Judul catatan", de: "Notiztitel", fr: "Titre de la note", pt: "Título da nota", zh: "笔记标题", ja: "メモのタイトル", hi: "नोट का शीर्षक" },
    "Save title": { ru: "Сохранить заголовок", es: "Guardar título", id: "Simpan judul", de: "Titel speichern", fr: "Enregistrer le titre", pt: "Guardar título", zh: "保存标题", ja: "タイトルを保存", hi: "शीर्षक सहेजें" },
    "Use system text size": { ru: "Использовать системный размер текста", es: "Usar tamaño de texto del sistema", id: "Gunakan ukuran teks sistem", de: "Systemschriftgröße verwenden", fr: "Utiliser la taille de texte du système", pt: "Usar o tamanho de texto do sistema", zh: "使用系统字号", ja: "システムの文字サイズを使用", hi: "सिस्टम पाठ आकार का उपयोग करें" },
    "Appearance and Language": {
        ru: "Внешний вид и язык", es: "Apariencia e idioma", id: "Tampilan dan bahasa", de: "Erscheinungsbild und Sprache",
        fr: "Apparence et langue", pt: "Aparência e idioma", zh: "外观与语言", ja: "外観と言語", hi: "दिखावट और भाषा"
    },
    "Language": {
        ru: "Язык", es: "Idioma", id: "Bahasa", de: "Sprache", fr: "Langue", pt: "Idioma", zh: "语言", ja: "言語", hi: "भाषा"
    },
    "System language": {
        ru: "Язык системы", es: "Idioma del sistema", id: "Bahasa sistem", de: "Systemsprache",
        fr: "Langue du système", pt: "Idioma do sistema", zh: "系统语言", ja: "システムの言語", hi: "सिस्टम की भाषा"
    },
    "Settings": {
        ru: "Настройки", es: "Configuración", id: "Pengaturan", de: "Einstellungen",
        fr: "Paramètres", pt: "Configurações", zh: "设置", ja: "設定", hi: "सेटिंग्स"
    },
    "Could not save": { ru: "Не удалось сохранить", es: "No se pudo guardar", id: "Tidak dapat menyimpan", de: "Speichern fehlgeschlagen", fr: "Échec de l’enregistrement", pt: "Não foi possível salvar", zh: "保存失败", ja: "保存できませんでした", hi: "सहेजा नहीं जा सका" },
    "Show notes": { ru: "Показать заметки", es: "Mostrar notas", id: "Tampilkan catatan", de: "Notizen anzeigen", fr: "Afficher les notes", pt: "Mostrar notas", zh: "显示笔记", ja: "ノートを表示", hi: "नोट दिखाएँ" },
    "Quit": { ru: "Выход", es: "Salir", id: "Keluar", de: "Beenden", fr: "Quitter", pt: "Sair", zh: "退出", ja: "終了", hi: "बंद करें" },
    "System": { ru: "Системная", es: "Sistema", id: "Sistem", de: "System", fr: "Système", pt: "Sistema", zh: "系统", ja: "システム", hi: "सिस्टम" },
    "Use system font": { ru: "Использовать системный шрифт", es: "Usar fuente del sistema", id: "Gunakan fon sistem", de: "Systemschrift verwenden", fr: "Utiliser la police du système", pt: "Usar fonte do sistema", zh: "使用系统字体", ja: "システムフォントを使う", hi: "सिस्टम फ़ॉन्ट इस्तेमाल करें" },
    "Saved": {
        ru: "Сохранено", es: "Guardado", id: "Tersimpan", de: "Gespeichert",
        fr: "Enregistré", pt: "Salvo", zh: "已保存", ja: "保存済み", hi: "सहेजा गया"
    },
    "words": {
        ru: "слов", es: "palabras", id: "kata", de: "Wörter", fr: "mots", pt: "palavras", zh: "词", ja: "語", hi: "शब्द"
    },
    "chars": {
        ru: "симв.", es: "caract.", id: "karakter", de: "Zeichen", fr: "caractères", pt: "caract.", zh: "字符", ja: "文字", hi: "वर्ण"
    },
    "Format & Paper:": {
        ru: "Формат и бумага:", es: "Formato y papel:", id: "Format dan kertas:", de: "Format und Papier:",
        fr: "Format et papier :", pt: "Formato e papel:", zh: "格式与纸张：", ja: "形式と用紙:", hi: "फ़ॉर्मैट और काग़ज़:"
    },
    "Plain Text": {
        ru: "Простой текст", es: "Texto sin formato", id: "Teks polos", de: "Klartext",
        fr: "Texte brut", pt: "Texto simples", zh: "纯文本", ja: "プレーンテキスト", hi: "सादा टेक्स्ट"
    },
    "Ruled": {
        ru: "В линейку", es: "Con líneas", id: "Bergaris", de: "Liniert",
        fr: "Ligné", pt: "Pautado", zh: "横线纸", ja: "罫線あり", hi: "रेखाओं वाला"
    },
    "Plain Paper": {
        ru: "Без линеек", es: "Sin líneas", id: "Tanpa garis", de: "Unliniert",
        fr: "Sans lignes", pt: "Sem pauta", zh: "无横线", ja: "罫線なし", hi: "बिना रेखाओं वाला"
    },
    "Dock edge:": {
        ru: "Край экрана:", es: "Borde de la pantalla:", id: "Tepi layar:", de: "Bildschirmrand:",
        fr: "Bord de l’écran :", pt: "Borda da tela:", zh: "屏幕边缘：", ja: "画面の端:", hi: "स्क्रीन का किनारा:"
    },
    "Idle display mode:": {
        ru: "В режиме ожидания:", es: "En reposo:", id: "Saat tidak aktif:", de: "Anzeige im Ruhezustand:",
        fr: "Affichage au repos :", pt: "Em repouso:", zh: "空闲显示方式：", ja: "待機時の表示:", hi: "निष्क्रिय होने पर:"
    },
    "Hidden (Hover)": {
        ru: "До наведения", es: "Oculto hasta señalar", id: "Tampil saat diarahkan", de: "Bei Mausberührung",
        fr: "Au survol", pt: "Ao passar o cursor", zh: "悬停时显示", ja: "ホバー時に表示", hi: "होवर पर दिखाएँ"
    },
    "Dots": {
        ru: "Точки", es: "Puntos", id: "Titik", de: "Punkte",
        fr: "Points", pt: "Pontos", zh: "圆点", ja: "ドット", hi: "बिंदु"
    },
    "Always open": {
        ru: "Всегда открыто", es: "Siempre abierto", id: "Selalu terbuka", de: "Immer offen",
        fr: "Toujours ouvert", pt: "Sempre aberto", zh: "始终展开", ja: "常に表示", hi: "हमेशा खुला"
    },
    "Ink:": {
        ru: "Цвет текста:", es: "Color del texto:", id: "Warna teks:", de: "Textfarbe:",
        fr: "Couleur du texte :", pt: "Cor do texto:", zh: "文字颜色：", ja: "文字色:", hi: "टेक्स्ट का रंग:"
    },
    "Auto": {
        ru: "Авто", es: "Automático", id: "Otomatis", de: "Automatisch", fr: "Auto", pt: "Automático", zh: "自动", ja: "自動", hi: "स्वचालित"
    },
    "Dark": {
        ru: "Тёмный", es: "Oscuro", id: "Gelap", de: "Dunkel", fr: "Foncé", pt: "Escuro", zh: "深色", ja: "暗い", hi: "गहरा"
    },
    "Light": {
        ru: "Светлый", es: "Claro", id: "Terang", de: "Hell", fr: "Clair", pt: "Claro", zh: "浅色", ja: "明るい", hi: "हल्का"
    },
    "Black": {
        ru: "Чёрный", es: "Negro", id: "Hitam", de: "Schwarz", fr: "Noir", pt: "Preto", zh: "黑色", ja: "黒", hi: "काला"
    },
    "Use system background": {
        ru: "Использовать фон системы", es: "Usar el fondo del sistema", id: "Gunakan latar sistem", de: "Systemhintergrund verwenden",
        fr: "Utiliser l’arrière-plan système", pt: "Usar o plano de fundo do sistema", zh: "使用系统背景", ja: "システムの背景を使う", hi: "सिस्टम की पृष्ठभूमि इस्तेमाल करें"
    },
    "Formatted editing (may change text layout)": {
        ru: "Форматирование при редактировании (может менять разметку текста)",
        es: "Edición con formato (puede cambiar la disposición del texto)",
        id: "Penyuntingan berformat (dapat mengubah tata letak teks)",
        de: "Formatiertes Bearbeiten (kann das Textlayout ändern)",
        fr: "Édition avec mise en forme (peut modifier la disposition du texte)",
        pt: "Edição formatada (pode alterar o layout do texto)", zh: "格式化编辑（可能改变文字布局）",
        ja: "書式付き編集（テキストの配置が変わる場合があります）", hi: "फ़ॉर्मैट के साथ संपादन (टेक्स्ट का लेआउट बदल सकता है)"
    },
    "Keep off to preserve pasted lines and spaces.": {
        ru: "Оставьте выключенным, чтобы сохранить строки и пробелы при вставке.",
        es: "Desactívalo para conservar las líneas y los espacios al pegar.",
        id: "Nonaktifkan untuk mempertahankan baris dan spasi saat menempel.",
        de: "Deaktivieren, um Zeilen und Leerzeichen beim Einfügen beizubehalten.",
        fr: "Laissez cette option désactivée pour conserver les lignes et espaces collés.",
        pt: "Mantenha desativado para preservar linhas e espaços ao colar.", zh: "保持关闭可保留粘贴内容的换行与空格。",
        ja: "貼り付けた改行と空白を保つにはオフにします。", hi: "पेस्ट की गई पंक्तियाँ और खाली जगह बनाए रखने के लिए इसे बंद रखें।"
    },
    "The first colour is the permanent default. Select a swatch to adjust it manually, reorder or remove it.": {
        ru: "Первый цвет используется по умолчанию и не удаляется. Выберите цвет, чтобы изменить его, переместить или удалить.",
        es: "El primer color es el predeterminado y es permanente. Selecciona una muestra para ajustarla, moverla o quitarla.",
        id: "Warna pertama adalah warna bawaan tetap. Pilih warna untuk menyesuaikan, memindahkan, atau menghapusnya.",
        de: "Die erste Farbe ist dauerhaft der Standard. Wählen Sie eine Farbe, um sie anzupassen, zu verschieben oder zu entfernen.",
        fr: "La première couleur reste celle par défaut. Sélectionnez une couleur pour la modifier, la déplacer ou la supprimer.",
        pt: "A primeira cor é o padrão permanente. Selecione uma amostra para editá-la, movê-la ou removê-la.",
        zh: "第一种颜色始终为默认色。选择色块可手动调整、移动或移除。",
        ja: "最初の色は既定色です。色見本を選ぶと、調整、並べ替え、削除ができます。",
        hi: "पहला रंग स्थायी डिफ़ॉल्ट है। किसी रंग को बदलने, खिसकाने या हटाने के लिए उसे चुनें।"
    },
    "System picker…": {
        ru: "Системная палитра…", es: "Selector del sistema…", id: "Pemilih warna sistem…", de: "Systemfarbauswahl…",
        fr: "Sélecteur système…", pt: "Seletor do sistema…", zh: "系统取色器…", ja: "システムの色選択…", hi: "सिस्टम का रंग चयन…"
    },
    "notes": {
        ru: "заметок", es: "notas", id: "catatan", de: "Notizen", fr: "notes",
        pt: "notas", zh: "条笔记", ja: "件のメモ", hi: "नोट्स"
    },
    "NEW NOTE": {
        ru: "НОВАЯ ЗАМЕТКА", es: "NUEVA NOTA", id: "CATATAN BARU", de: "NEUE NOTIZ",
        fr: "NOUVELLE NOTE", pt: "NOVA NOTA", zh: "新建笔记", ja: "新しいメモ", hi: "नया नोट"
    },
    "New note": {
        ru: "Новая заметка", es: "Nueva nota", id: "Catatan baru", de: "Neue Notiz",
        fr: "Nouvelle note", pt: "Nova nota", zh: "新建笔记", ja: "新しいメモ", hi: "नया नोट"
    },
    "Archive": {
        ru: "Архив", es: "Archivo", id: "Arsip", de: "Archiv", fr: "Archive",
        pt: "Arquivo", zh: "归档", ja: "アーカイブ", hi: "संग्रह"
    },
    "No archived notes": {
        ru: "Нет архивированных заметок", es: "No hay notas archivadas", id: "Tidak ada catatan yang diarsipkan",
        de: "Keine archivierten Notizen", fr: "Aucune note archivée", pt: "Não há notas arquivadas",
        zh: "没有已归档的笔记", ja: "アーカイブ済みのメモはありません", hi: "कोई संग्रहीत नोट नहीं"
    },
    "saved here": {
        ru: "сохранено здесь", es: "guardadas aquí", id: "tersimpan di sini", de: "hier gespeichert",
        fr: "enregistrées ici", pt: "salvas aqui", zh: "条已保存", ja: "件を保存", hi: "यहाँ सहेजे गए"
    },
    "Clear archive": {
        ru: "Очистить архив", es: "Vaciar archivo", id: "Bersihkan arsip", de: "Archiv leeren",
        fr: "Vider l’archive", pt: "Limpar arquivo", zh: "清空归档", ja: "アーカイブを消去", hi: "संग्रह साफ़ करें"
    },
    "Clear archive?": {
        ru: "Очистить архив?", es: "¿Vaciar el archivo?", id: "Bersihkan arsip?", de: "Archiv leeren?",
        fr: "Vider l’archive ?", pt: "Limpar o arquivo?", zh: "清空归档？", ja: "アーカイブを消去しますか？", hi: "संग्रह साफ़ करें?"
    },
    "All archived notes will be deleted permanently.": {
        ru: "Все архивированные заметки будут удалены без возможности восстановления.",
        es: "Todas las notas archivadas se eliminarán permanentemente.", id: "Semua catatan yang diarsipkan akan dihapus permanen.",
        de: "Alle archivierten Notizen werden dauerhaft gelöscht.", fr: "Toutes les notes archivées seront supprimées définitivement.",
        pt: "Todas as notas arquivadas serão excluídas permanentemente.", zh: "所有已归档的笔记都将永久删除。", ja: "アーカイブ済みのメモはすべて完全に削除されます。", hi: "सभी संग्रहीत नोट स्थायी रूप से हटा दिए जाएँगे।"
    },
    "Cancel": {
        ru: "Отмена", es: "Cancelar", id: "Batal", de: "Abbrechen", fr: "Annuler", pt: "Cancelar", zh: "取消", ja: "キャンセル", hi: "रद्द करें"
    },
    "Restore": {
        ru: "Восстановить", es: "Restaurar", id: "Pulihkan", de: "Wiederherstellen",
        fr: "Restaurer", pt: "Restaurar", zh: "恢复", ja: "復元", hi: "पुनर्स्थापित"
    },
    "Restore and open": {
        ru: "Восстановить и открыть", es: "Restaurar y abrir", id: "Pulihkan dan buka", de: "Wiederherstellen und öffnen",
        fr: "Restaurer et ouvrir", pt: "Restaurar e abrir", zh: "恢复并打开", ja: "復元して開く", hi: "पुनर्स्थापित करें और खोलें"
    },
    "Editing:": {
        ru: "Редактирование:", es: "Edición:", id: "Penyuntingan:", de: "Bearbeitung:",
        fr: "Édition :", pt: "Edição:", zh: "编辑：", ja: "編集:", hi: "संपादन:"
    },
    "Delete permanently": {
        ru: "Удалить навсегда", es: "Eliminar permanentemente", id: "Hapus permanen", de: "Dauerhaft löschen",
        fr: "Supprimer définitivement", pt: "Excluir permanentemente", zh: "永久删除", ja: "完全に削除", hi: "स्थायी रूप से हटाएँ"
    },
    "Nothing in archive": {
        ru: "Архив пуст", es: "El archivo está vacío", id: "Arsip kosong", de: "Das Archiv ist leer",
        fr: "L’archive est vide", pt: "O arquivo está vazio", zh: "归档为空", ja: "アーカイブは空です", hi: "संग्रह खाली है"
    },
    "Archived notes can be restored here.": {
        ru: "Сюда можно вернуть архивированные заметки.", es: "Aquí puedes restaurar las notas archivadas.",
        id: "Catatan yang diarsipkan dapat dipulihkan di sini.", de: "Archivierte Notizen können hier wiederhergestellt werden.",
        fr: "Les notes archivées peuvent être restaurées ici.", pt: "As notas arquivadas podem ser restauradas aqui.",
        zh: "可以在此处恢复已归档的笔记。", ja: "ここでアーカイブ済みのメモを復元できます。", hi: "संग्रहीत नोट यहाँ पुनर्स्थापित किए जा सकते हैं।"
    },
    "Close archive": {
        ru: "Закрыть архив", es: "Cerrar archivo", id: "Tutup arsip", de: "Archiv schließen",
        fr: "Fermer l’archive", pt: "Fechar arquivo", zh: "关闭归档", ja: "アーカイブを閉じる", hi: "संग्रह बंद करें"
    },
    "Welcome to Hide Notes": {
        ru: "Добро пожаловать в Hide Notes", es: "Bienvenido a Hide Notes", id: "Selamat datang di Hide Notes",
        de: "Willkommen bei Hide Notes", fr: "Bienvenue dans Hide Notes", pt: "Bem-vindo ao Hide Notes",
        zh: "欢迎使用 Hide Notes", ja: "Hide Notes へようこそ", hi: "Hide Notes में आपका स्वागत है"
    },
    "Hover the edge tab to open your notes.": {
        ru: "Наведите курсор на плашку у края экрана.", es: "Pasa el cursor por la pestaña del borde para abrir tus notas.",
        id: "Arahkan kursor ke tab tepi untuk membuka catatan.", de: "Bewege den Zeiger auf den Rand-Tab, um Notizen zu öffnen.",
        fr: "Survolez l’onglet du bord pour ouvrir vos notes.", pt: "Passe o cursor na aba da borda para abrir suas notas.",
        zh: "悬停边缘标签即可打开笔记。", ja: "端のタブにホバーしてメモを開きます。", hi: "नोट्स खोलने के लिए किनारे के टैब पर होवर करें।"
    },
    "Untitled note": {
        ru: "Новая заметка", es: "Nota sin título", id: "Catatan tanpa judul", de: "Unbenannte Notiz",
        fr: "Note sans titre", pt: "Nota sem título", zh: "无标题笔记", ja: "無題のメモ", hi: "शीर्षकहीन नोट"
    },
    "Archived": {
        ru: "В архиве", es: "Archivada", id: "Diarsipkan", de: "Archiviert", fr: "Archivée",
        pt: "Arquivada", zh: "已归档", ja: "アーカイブ済み", hi: "संग्रहीत"
    },
    "Undo": {
        ru: "Отменить", es: "Deshacer", id: "Urungkan", de: "Rückgängig", fr: "Annuler",
        pt: "Desfazer", zh: "撤销", ja: "元に戻す", hi: "पूर्ववत करें"
    },
    "Undo archive": {
        ru: "Отменить архивирование", es: "Deshacer archivado", id: "Urungkan pengarsipan", de: "Archivierung rückgängig machen",
        fr: "Annuler l’archivage", pt: "Desfazer arquivamento", zh: "撤销归档", ja: "アーカイブを元に戻す", hi: "संग्रहण पूर्ववत करें"
    },
    "Saved · just now": {
        ru: "Сохранено · только что", es: "Guardado · ahora mismo", id: "Tersimpan · baru saja", de: "Gespeichert · gerade eben",
        fr: "Enregistré · à l’instant", pt: "Salvo · agora mesmo", zh: "已保存 · 刚刚", ja: "保存済み · たった今", hi: "सहेजा गया · अभी"
    },
    "Saving…": {
        ru: "Сохранение…", es: "Guardando…", id: "Menyimpan…", de: "Speichern…",
        fr: "Enregistrement…", pt: "Salvando…", zh: "正在保存…", ja: "保存中…", hi: "सहेजा जा रहा है…"
    },
    "Collapse note": {
        ru: "Свернуть заметку", es: "Contraer nota", id: "Ciutkan catatan", de: "Notiz einklappen",
        fr: "Réduire la note", pt: "Recolher nota", zh: "收起笔记", ja: "メモを折りたたむ", hi: "नोट संक्षिप्त करें"
    },
    "Start writing…": {
        ru: "Начните писать…", es: "Empieza a escribir…", id: "Mulai menulis…", de: "Schreiben beginnen…",
        fr: "Commencez à écrire…", pt: "Comece a escrever…", zh: "开始书写…", ja: "書き始める…", hi: "लिखना शुरू करें…"
    },
    "Toggle task: ": {
        ru: "Переключить задачу: ", es: "Alternar tarea: ", id: "Alihkan tugas: ", de: "Aufgabe umschalten: ",
        fr: "Basculer la tâche : ", pt: "Alternar tarefa: ", zh: "切换任务：", ja: "タスクを切り替え: ", hi: "कार्य बदलें: "
    },
    "Bold": {
        ru: "Жирный", es: "Negrita", id: "Tebal", de: "Fett", fr: "Gras", pt: "Negrito", zh: "粗体", ja: "太字", hi: "बोल्ड"
    },
    "Italic": {
        ru: "Курсив", es: "Cursiva", id: "Miring", de: "Kursiv", fr: "Italique", pt: "Itálico", zh: "斜体", ja: "斜体", hi: "इटैलिक"
    },
    "Strikethrough": {
        ru: "Зачёркнутый", es: "Tachado", id: "Coret", de: "Durchgestrichen", fr: "Barré", pt: "Tachado", zh: "删除线", ja: "取り消し線", hi: "स्ट्राइकथ्रू"
    },
    "Quote": {
        ru: "Цитата", es: "Cita", id: "Kutipan", de: "Zitat", fr: "Citation", pt: "Citação", zh: "引用", ja: "引用", hi: "उद्धरण"
    },
    "Checklist": {
        ru: "Чек-лист", es: "Lista de tareas", id: "Daftar periksa", de: "Checkliste", fr: "Liste de tâches",
        pt: "Lista de verificação", zh: "清单", ja: "チェックリスト", hi: "चेकलिस्ट"
    },
    "Toggle ruled paper": {
        ru: "Линейки в заметке", es: "Líneas en la nota", id: "Garis di catatan", de: "Linien in der Notiz",
        fr: "Lignes dans la note", pt: "Linhas na nota", zh: "笔记横线", ja: "メモの罫線", hi: "नोट में लाइनें"
    },
    "Archive note": {
        ru: "Архивировать заметку", es: "Archivar nota", id: "Arsipkan catatan", de: "Notiz archivieren",
        fr: "Archiver la note", pt: "Arquivar nota", zh: "归档笔记", ja: "メモをアーカイブ", hi: "नोट संग्रहीत करें"
    },
    "Open archive": {
        ru: "Открыть архив", es: "Abrir archivo", id: "Buka arsip", de: "Archiv öffnen",
        fr: "Ouvrir l’archive", pt: "Abrir arquivo", zh: "打开归档", ja: "アーカイブを開く", hi: "संग्रह खोलें"
    },
    "Date unavailable": {
        ru: "Дата недоступна", es: "Fecha no disponible", id: "Tanggal tidak tersedia", de: "Datum nicht verfügbar",
        fr: "Date indisponible", pt: "Data indisponível", zh: "日期不可用", ja: "日付なし", hi: "तारीख उपलब्ध नहीं"
    },
    "Custom colour": {
        ru: "Свой цвет", es: "Color personalizado", id: "Warna kustom", de: "Eigene Farbe",
        fr: "Couleur personnalisée", pt: "Cor personalizada", zh: "自定义颜色", ja: "カスタム色", hi: "कस्टम रंग"
    },
    "Pick custom colour": {
        ru: "Выбрать цвет вручную", es: "Elegir color manual", id: "Pilih warna manual", de: "Farbe manuell wählen",
        fr: "Choisir une couleur manuelle", pt: "Escolher cor manual", zh: "手动选色", ja: "手動で色を選択", hi: "मैन्युअल रंग चुनें"
    },
    "Add to palette": {
        ru: "Добавить в палитру", es: "Añadir a la paleta", id: "Tambahkan ke palet", de: "Zur Palette hinzufügen",
        fr: "Ajouter à la palette", pt: "Adicionar à paleta", zh: "添加到调色板", ja: "パレットに追加", hi: "पैलेट में जोड़ें"
    },
    "Interface": { ru: "Интерфейс", es: "Interfaz", id: "Antarmuka", de: "Oberfläche", fr: "Interface", pt: "Interface", zh: "界面", ja: "インターフェース", hi: "इंटरफ़ेस" },
    "Language:": { ru: "Язык:", es: "Idioma:", id: "Bahasa:", de: "Sprache:", fr: "Langue :", pt: "Idioma:", zh: "语言：", ja: "言語:", hi: "भाषा: " },
    "Typography": { ru: "Типографика", es: "Tipografía", id: "Tipografi", de: "Typografie", fr: "Typographie", pt: "Tipografia", zh: "排版", ja: "タイポグラフィ", hi: "टाइपोग्राफी" },
    "Font source:": { ru: "Источник:", es: "Fuente:", id: "Sumber font:", de: "Schriftquelle:", fr: "Source :", pt: "Fonte:", zh: "字体来源：", ja: "フォント元:", hi: "फ़ॉन्ट स्रोत: " },
    "Use Plasma system font": { ru: "Использовать системный шрифт Plasma", es: "Usar la fuente del sistema Plasma", id: "Gunakan font sistem Plasma", de: "Plasma-Systemschrift verwenden", fr: "Utiliser la police système Plasma", pt: "Usar a fonte do sistema Plasma", zh: "使用 Plasma 系统字体", ja: "Plasma システムフォントを使用", hi: "Plasma सिस्टम फ़ॉन्ट का उपयोग करें" },
    "Text size:": { ru: "Размер текста:", es: "Tamaño del texto:", id: "Ukuran teks:", de: "Textgröße:", fr: "Taille du texte :", pt: "Tamanho do texto:", zh: "文字大小：", ja: "文字サイズ:", hi: "टेक्स्ट आकार: " },
    "Current:": { ru: "Текущий:", es: "Actual:", id: "Saat ini:", de: "Aktuell:", fr: "Actuel :", pt: "Atual:", zh: "当前：", ja: "現在:", hi: "वर्तमान: " },
    "Family:": { ru: "Гарнитура:", es: "Familia:", id: "Keluarga:", de: "Familie:", fr: "Famille :", pt: "Família:", zh: "字体：", ja: "ファミリー:", hi: "फ़ैमिली: " },
    "Choose note typeface": { ru: "Выбрать шрифт заметок", es: "Elegir fuente de las notas", id: "Pilih jenis huruf catatan", de: "Schriftart für Notizen wählen", fr: "Choisir la police des notes", pt: "Escolher fonte das notas", zh: "选择笔记字体", ja: "メモの書体を選択", hi: "नोट फ़ॉन्ट चुनें" },
    "Appearance": { ru: "Вид", es: "Apariencia", id: "Tampilan", de: "Erscheinungsbild", fr: "Apparence", pt: "Aparência", zh: "外观", ja: "外観", hi: "दिखावट" },
    "Style:": { ru: "Стиль:", es: "Estilo:", id: "Gaya:", de: "Stil:", fr: "Style :", pt: "Estilo:", zh: "样式：", ja: "スタイル:", hi: "शैली: " },
    "Appearance style": { ru: "Стиль оформления", es: "Estilo visual", id: "Gaya tampilan", de: "Darstellungsstil", fr: "Style d’apparence", pt: "Estilo de aparência", zh: "外观样式", ja: "外観スタイル", hi: "दिखावट शैली" },
    "Adaptive": { ru: "Адаптивный", es: "Adaptativo", id: "Adaptif", de: "Adaptiv", fr: "Adaptatif", pt: "Adaptável", zh: "自适应", ja: "アダプティブ", hi: "अनुकूल" },
    "Icons:": { ru: "Иконки:", es: "Iconos:", id: "Ikon:", de: "Symbole:", fr: "Icônes :", pt: "Ícones:", zh: "图标：", ja: "アイコン:", hi: "आइकन: " },
    "Use Plasma icon theme": { ru: "Использовать тему иконок Plasma", es: "Usar el tema de iconos de Plasma", id: "Gunakan tema ikon Plasma", de: "Plasma-Symbolthema verwenden", fr: "Utiliser le thème d’icônes Plasma", pt: "Usar o tema de ícones Plasma", zh: "使用 Plasma 图标主题", ja: "Plasma アイコンテーマを使用", hi: "Plasma आइकन थीम का उपयोग करें" },
    "Edge:": { ru: "Край:", es: "Borde:", id: "Tepi:", de: "Rand:", fr: "Bord :", pt: "Borda:", zh: "边缘：", ja: "端:", hi: "किनारा: " },
    "Right": { ru: "Справа", es: "Derecha", id: "Kanan", de: "Rechts", fr: "Droite", pt: "Direita", zh: "右侧", ja: "右", hi: "दायाँ" },
    "Left": { ru: "Слева", es: "Izquierda", id: "Kiri", de: "Links", fr: "Gauche", pt: "Esquerda", zh: "左侧", ja: "左", hi: "बायाँ" },
    "Top": { ru: "Сверху", es: "Arriba", id: "Atas", de: "Oben", fr: "Haut", pt: "Superior", zh: "顶部", ja: "上", hi: "ऊपर" },
    "Bottom": { ru: "Снизу", es: "Abajo", id: "Bawah", de: "Unten", fr: "Bas", pt: "Inferior", zh: "底部", ja: "下", hi: "नीचे" },
    "Sticks:": { ru: "Стики:", es: "Pestañas:", id: "Stik:", de: "Tabs:", fr: "Onglets :", pt: "Abas:", zh: "便签条：", ja: "スティック:", hi: "स्टिक: " },
    "Show note titles": { ru: "Показывать названия заметок", es: "Mostrar títulos de las notas", id: "Tampilkan judul catatan", de: "Notiztitel anzeigen", fr: "Afficher les titres des notes", pt: "Mostrar títulos das notas", zh: "显示笔记标题", ja: "メモのタイトルを表示", hi: "नोट शीर्षक दिखाएँ" },
    "While idle:": { ru: "В покое:", es: "En reposo:", id: "Saat diam:", de: "Im Ruhezustand:", fr: "Au repos :", pt: "Em repouso:", zh: "空闲时：", ja: "待機中:", hi: "निष्क्रिय: " },
    "Traffic light": { ru: "Светофор", es: "Semáforo", id: "Lampu lalu lintas", de: "Ampel", fr: "Feu tricolore", pt: "Semáforo", zh: "交通灯", ja: "信号", hi: "ट्रैफिक लाइट" },
    "Always show sticks": { ru: "Всегда показывать стики", es: "Mostrar siempre las pestañas", id: "Selalu tampilkan stik", de: "Tabs immer anzeigen", fr: "Toujours afficher les onglets", pt: "Sempre mostrar abas", zh: "始终显示便签条", ja: "スティックを常に表示", hi: "स्टिक हमेशा दिखाएँ" },
    "Hidden until hover": { ru: "Скрыть до наведения", es: "Ocultar hasta pasar el cursor", id: "Sembunyikan hingga diarahkan", de: "Bis zum Überfahren ausblenden", fr: "Masquer jusqu’au survol", pt: "Ocultar até passar o cursor", zh: "悬停前隐藏", ja: "ホバーまで非表示", hi: "होवर तक छिपाएँ" },
    "Fixed note size": { ru: "Фиксированный размер", es: "Tamaño fijo de la nota", id: "Ukuran catatan tetap", de: "Feste Notizgröße", fr: "Taille fixe de la note", pt: "Tamanho fixo da nota", zh: "固定笔记大小", ja: "メモの固定サイズ", hi: "नोट का निश्चित आकार" },
    "Width:": { ru: "Ширина:", es: "Ancho:", id: "Lebar:", de: "Breite:", fr: "Largeur :", pt: "Largura:", zh: "宽度：", ja: "幅:", hi: "चौड़ाई: " },
    "Height:": { ru: "Высота:", es: "Alto:", id: "Tinggi:", de: "Höhe:", fr: "Hauteur :", pt: "Altura:", zh: "高さ:", hi: "ऊँचाई: " },
    "Keep archived notes:": { ru: "Хранить заметки:", es: "Conservar notas archivadas:", id: "Simpan catatan yang diarsipkan:", de: "Archivierte Notizen behalten:", fr: "Conserver les notes archivées :", pt: "Manter notas arquivadas:", zh: "保留归档笔记：", ja: "アーカイブ済みメモの保持:", hi: "संग्रहीत नोट रखें: " },
    "Forever": { ru: "Всегда", es: "Siempre", id: "Selamanya", de: "Unbegrenzt", fr: "Toujours", pt: "Para sempre", zh: "永久", ja: "無期限", hi: "हमेशा" },
    "30 minutes": { ru: "30 минут", es: "30 minutos", id: "30 menit", de: "30 Minuten", fr: "30 minutes", pt: "30 minutos", zh: "30 分钟", ja: "30 分", hi: "30 मिनट" },
    "1 day": { ru: "1 день", es: "1 día", id: "1 hari", de: "1 Tag", fr: "1 jour", pt: "1 dia", zh: "1 天", ja: "1 日", hi: "1 दिन" },
    "7 days": { ru: "7 дней", es: "7 días", id: "7 hari", de: "7 Tage", fr: "7 jours", pt: "7 dias", zh: "7 天", ja: "7 日", hi: "7 दिन" },
    "30 days": { ru: "30 дней", es: "30 días", id: "30 hari", de: "30 Tage", fr: "30 jours", pt: "30 dias", zh: "30 天", ja: "30 日", hi: "30 दिन" },
    "Colours": { ru: "Цвета", es: "Colores", id: "Warna", de: "Farben", fr: "Couleurs", pt: "Cores", zh: "颜色", ja: "色", hi: "रंग" },
    "Palette:": { ru: "Палитра:", es: "Paleta:", id: "Palet:", de: "Palette:", fr: "Palette :", pt: "Paleta:", zh: "调色板：", ja: "パレット:", hi: "पैलेट: " },
    "Select colour ": { ru: "Выбрать цвет ", es: "Seleccionar color ", id: "Pilih warna ", de: "Farbe auswählen ", fr: "Sélectionner la couleur ", pt: "Selecionar cor ", zh: "选择颜色 ", ja: "色を選択 ", hi: "रंग चुनें " },
    "Add colour": { ru: "Добавить цвет", es: "Añadir color", id: "Tambah warna", de: "Farbe hinzufügen", fr: "Ajouter une couleur", pt: "Adicionar cor", zh: "添加颜色", ja: "色を追加", hi: "रंग जोड़ें" },
    "Edit": { ru: "Изменить", es: "Editar", id: "Edit", de: "Bearbeiten", fr: "Modifier", pt: "Editar", zh: "编辑", ja: "編集", hi: "संपादित करें" },
    "Edit selected colour": { ru: "Изменить выбранный цвет", es: "Editar el color seleccionado", id: "Edit warna yang dipilih", de: "Ausgewählte Farbe bearbeiten", fr: "Modifier la couleur sélectionnée", pt: "Editar a cor selecionada", zh: "编辑所选颜色", ja: "選択した色を編集", hi: "चयनित रंग संपादित करें" },
    "Move colour left": { ru: "Переместить цвет левее", es: "Mover el color a la izquierda", id: "Pindahkan warna ke kiri", de: "Farbe nach links verschieben", fr: "Déplacer la couleur à gauche", pt: "Mover cor para a esquerda", zh: "将颜色左移", ja: "色を左へ移動", hi: "रंग बाएँ ले जाएँ" },
    "Move colour right": { ru: "Переместить цвет правее", es: "Mover el color a la derecha", id: "Pindahkan warna ke kanan", de: "Farbe nach rechts verschieben", fr: "Déplacer la couleur à droite", pt: "Mover cor para a direita", zh: "将颜色右移", ja: "色を右へ移動", hi: "रंग दाएँ ले जाएँ" },
    "Remove selected colour": { ru: "Удалить выбранный цвет", es: "Eliminar el color seleccionado", id: "Hapus warna yang dipilih", de: "Ausgewählte Farbe entfernen", fr: "Supprimer la couleur sélectionnée", pt: "Remover a cor selecionada", zh: "删除所选颜色", ja: "選択した色を削除", hi: "चयनित रंग हटाएँ" },
    "Choose colour": { ru: "Выберите цвет", es: "Elige un color", id: "Pilih warna", de: "Farbe auswählen", fr: "Choisir une couleur", pt: "Escolher cor", zh: "选择颜色", ja: "色を選択", hi: "रंग चुनें" },
    "Choose typeface": { ru: "Выберите шрифт", es: "Elige una fuente", id: "Pilih jenis huruf", de: "Schriftart auswählen", fr: "Choisir une police", pt: "Escolher fonte", zh: "选择字体", ja: "書体を選択", hi: "फ़ॉन्ट चुनें" },
    "System size ": { ru: "Системный размер ", es: "Tamaño del sistema ", id: "Ukuran sistem ", de: "Systemgröße ", fr: "Taille système ", pt: "Tamanho do sistema ", zh: "系统大小 ", ja: "システムサイズ ", hi: "सिस्टम आकार " },
    " pt is used with a ": { ru: " pt используется с минимумом ", es: " pt se usa con un mínimo de ", id: " pt digunakan dengan minimum ", de: " pt wird mit mindestens ", fr: " pt est utilisé avec un minimum de ", pt: " pt é usado com um mínimo de ", zh: " pt，最小值为 ", ja: " pt、最小 ", hi: " pt का उपयोग न्यूनतम " },
    " px minimum.": { ru: " px.", es: " px.", id: " px.", de: " px.", fr: " px.", pt: " px.", zh: " px。", ja: " px 以上。", hi: " px।" },
    "Experimental: replaces bundled Phosphor vectors with the active Plasma icon theme.": {
        ru: "Экспериментально: заменяет локальные Phosphor на иконки активной темы Plasma.",
        es: "Experimental: sustituye los vectores Phosphor incluidos por el tema de iconos activo de Plasma.",
        id: "Eksperimental: mengganti vektor Phosphor bawaan dengan tema ikon Plasma yang aktif.",
        de: "Experimentell: ersetzt die enthaltenen Phosphor-Vektoren durch das aktive Plasma-Symbolthema.",
        fr: "Expérimental : remplace les vecteurs Phosphor inclus par le thème d’icônes Plasma actif.",
        pt: "Experimental: substitui os vetores Phosphor incluídos pelo tema de ícones Plasma ativo.",
        zh: "实验功能：使用当前 Plasma 图标主题替代内置 Phosphor 矢量图标。",
        ja: "実験的機能: 内蔵 Phosphor ベクターをアクティブな Plasma アイコンテーマに置き換えます。",
        hi: "प्रायोगिक: बंडल किए गए Phosphor वेक्टर को सक्रिय Plasma आइकन थीम से बदलता है।"
    }
}

function supportedCode(value) {
    const code = typeof value === "string" ? value.trim().toLowerCase().split(/[-_.@]/)[0] : ""
    return languageDefinitions.some(entry => entry.code === code) ? code : ""
}

function normalize(value) {
    return supportedCode(value) || "en"
}

function effectiveLanguage(configured, systemLanguages) {
    const preferred = supportedCode(configured)
    if (preferred) return preferred
    const languages = typeof systemLanguages === "string" ? [systemLanguages] : (systemLanguages || [])
    for (let index = 0; index < languages.length; index += 1) {
        const code = supportedCode(languages[index])
        if (code) return code
    }
    return "en"
}

function languageOptions(displayLanguage) {
    return [{ code: "", text: text(displayLanguage, "System language") }].concat(languageDefinitions)
}

function languageIndex(value) {
    const code = supportedCode(value)
    return languageDefinitions.findIndex(entry => entry.code === code) + 1
}

function text(language, english, russian) {
    const locale = normalize(language)
    if (locale === "tr") {
        return turkish[english] || english
    }
    if (locale === "en") {
        return english
    }
    const entry = translations[english]
    return (entry && entry[locale]) || (locale === "ru" && russian) || english
}
