export default {
  key: "support_security_mobile",
  icon: "support_agent",
  title: {
    en: "Support, security & mobile",
    vi: "Hỗ trợ, bảo mật & di động",
    es: "Soporte, seguridad y móvil",
    fr: "Support, sécurité et mobile",
    id: "Dukungan, keamanan & mobile"
  },
  questions: [
    {
      slug: "contact-support",
      question: {
        en: "How do I contact support?",
        vi: "Làm sao liên hệ hỗ trợ?",
        es: "¿Cómo me comunico con el soporte?",
        fr: "Comment puis-je contacter le support?",
        id: "Bagaimana cara menghubungi dukungan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Help Center from the System group and create a ticket. Include the page or operation, what you expected, what actually happened, and the approximate time; add a screenshot or file if it helps. The ticket goes to the support pool, and replies and status changes stay on the ticket. Use this FAQ first for how-to questions; use Help Center for a problem with your company's data or access.",
            vi: "Mở Trung tâm hỗ trợ trong nhóm Hệ thống và tạo phiếu. Ghi rõ trang hoặc vận hành, điều bạn mong đợi, điều thực tế xảy ra và thời gian gần đúng; thêm ảnh chụp hoặc tệp nếu hữu ích. Phiếu vào hàng đợi hỗ trợ, và phản hồi cùng thay đổi trạng thái nằm trên phiếu. Dùng FAQ này trước cho câu hỏi cách làm; dùng Trung tâm hỗ trợ khi có sự cố với dữ liệu hoặc quyền truy cập của công ty.",
            es: "Abra el Centro de ayuda desde el grupo Sistema y cree un ticket. Incluye la página u operación, lo que esperabas, lo que realmente sucedió y el tiempo aproximado; agregue una captura de pantalla o un archivo si le ayuda. El ticket pasa al grupo de soporte y las respuestas y los cambios de estado permanecen en el ticket. Utilice estas preguntas frecuentes primero para preguntas prácticas; utilice el Centro de ayuda si tiene algún problema con los datos o el acceso de su empresa.",
            fr: "Ouvrez le centre d'aide du groupe Système et créez un ticket. Inclure la page ou l'opération, ce que vous attendiez, ce qui s'est réellement passé, et l'heure approximative; ajouter une capture d'écran ou un fichier si cela vous aide. Le ticket va au pool de support, et les réponses et les changements de statut restent sur le ticket. Utilisez cette FAQ d'abord pour des questions pratiques; utilisez le Centre d'aide pour résoudre un problème avec les données de votre entreprise ou l'accès.",
            id: "Buka Pusat Bantuan dari kelompok Sistem dan buat tiket. Sertakan halaman atau operasi, apa yang Anda harapkan, apa yang sebenarnya terjadi, dan perkiraan waktu; tambahkan cuplikan layar atau berkas jika membantu. Tiket pergi ke kolam dukungan, dan membalas dan status perubahan tetap pada tiket. Gunakan FAQ ini untuk pertanyaan, gunakan Pusat Bantuan untuk masalah dengan data atau akses perusahaan Anda."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Help Center", vi: "Mở Trung tâm hỗ trợ" }, path: "company_company_tickets_path" }
          ]
        }
      ]
    },
    {
      slug: "support-ticket-statuses",
      question: {
        en: "What are the support ticket statuses, priorities, and categories?",
        vi: "Trạng thái, mức ưu tiên và danh mục của phiếu hỗ trợ là gì?",
        es: "¿Cuáles son los estados, prioridades y categorías de los tickets de soporte?",
        fr: "Quels sont les statuts, les priorités et les catégories des billets de soutien?",
        id: "Apa status tiket dukungan, prioritas, dan kategori?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A support ticket moves through open, in progress, waiting for customer, resolved, closed, or cancelled; only support changes the status, while you can reply and rate the resolution. Priority is low, medium, high, or urgent. Category is billing, technical, account, feature request, or other. Those fields help route the ticket; they do not change your company's plan or guarantee a response time.",
            vi: "Phiếu hỗ trợ đi qua các trạng thái mở, đang xử lý, chờ khách hàng, đã giải quyết, đã đóng hoặc đã hủy; chỉ hỗ trợ đổi trạng thái, còn bạn có thể trả lời và đánh giá kết quả. Mức ưu tiên là thấp, trung bình, cao hoặc khẩn cấp. Danh mục là thanh toán, kỹ thuật, tài khoản, yêu cầu tính năng hoặc khác. Các trường này giúp định tuyến phiếu; chúng không đổi gói công ty hay bảo đảm thời gian phản hồi.",
            es: "Un ticket de soporte pasa por abierto, en progreso, en espera de cliente, resuelto, cerrado o cancelado; solo el soporte cambia el estado, mientras que usted puede responder y calificar la resolución. La prioridad es baja, media, alta o urgente. La categoría es facturación, técnica, cuenta, solicitud de función u otra. Esos campos ayudan a enrutar el ticket; no cambian el plan de su empresa ni garantizan un tiempo de respuesta.",
            fr: "Un ticket de support passe à travers ouvert, en cours, en attente pour le client, résolu, fermé, ou annulé; seulement le support modifie le statut, tandis que vous pouvez répondre et noter la résolution. La priorité est faible, moyenne, élevée ou urgente. Catégorie : facturation, technique, compte, demande de fonctionnalités ou autre. Ces champs aident à acheminer le billet; ils ne changent pas le plan de votre entreprise ou garantissent un temps de réponse.",
            id: "Sebuah tiket dukungan bergerak melalui terbuka, dalam proses, menunggu pelanggan, diselesaikan, ditutup, atau dibatalkan; hanya dukungan perubahan status, sementara Anda dapat menjawab dan menilai resolusi. Prioritas rendah, sedang, tinggi, atau mendesak. Kategori tagihan, teknis, akun, permintaan fitur, atau lainnya. Bidang-bidang membantu rute tiket, mereka tidak mengubah rencana perusahaan Anda atau menjamin waktu respon."
          }
        }
      ]
    },
    {
      slug: "company-ticket-versus-internal-ticket",
      question: {
        en: "What is the difference between a Company Ticket and an internal Ticket?",
        vi: "Phiếu công ty và phiếu nội bộ khác nhau thế nào?",
        es: "¿Cuál es la diferencia entre un Boleto de Empresa y un Boleto interno?",
        fr: "Quelle est la différence entre un billet d'entreprise et un billet interne?",
        id: "Apa perbedaan antara Tiket Perusahaan dan Tiket internal?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A Company Ticket is a support conversation between your company and the app, created from Help Center. An internal Ticket is an issue tracker for your own employees, created from the Sales group's Tickets page and following a category workflow. They share some workflow machinery but have different audiences, permissions, and status vocabularies. If you need the app to fix an account or data problem, use Help Center; if your team needs to track a task, use Tickets.",
            vi: "Phiếu công ty là cuộc trao đổi hỗ trợ giữa công ty bạn và ứng dụng, tạo từ Trung tâm hỗ trợ. Phiếu nội bộ là công cụ theo dõi vấn đề cho nhân viên của bạn, tạo từ trang Tickets trong nhóm Bán hàng và theo quy trình của danh mục. Hai loại dùng chung một phần máy quy trình nhưng khác đối tượng, quyền và bộ trạng thái. Nếu cần ứng dụng sửa tài khoản hoặc dữ liệu, dùng Trung tâm hỗ trợ; nếu nhóm cần theo dõi công việc, dùng Tickets.",
            es: "Un ticket de empresa es una conversación de soporte entre su empresa y la aplicación, creada desde el Centro de ayuda. Un Ticket interno es un rastreador de problemas para sus propios empleados, creado desde la página Tickets del grupo de Ventas y siguiendo un flujo de trabajo de categoría. Comparten cierta maquinaria de flujo de trabajo, pero tienen diferentes audiencias, permisos y vocabularios de estado. Si necesita la aplicación para solucionar un problema de cuenta o de datos, utilice el Centro de ayuda; Si su equipo necesita realizar un seguimiento de una tarea, utilice Tickets.",
            fr: "Un ticket d'entreprise est une conversation de support entre votre entreprise et l'application, créée à partir du Centre d'aide. Un Ticket interne est un traqueur de problèmes pour vos propres employés, créé à partir de la page Tickets du groupe de ventes et suivant un flux de travail de catégorie. Ils partagent certaines machines de workflow mais ont différents publics, permissions et vocabulaires de statut. Si vous avez besoin de l'application pour résoudre un problème de compte ou de données, utilisez le Centre d'aide; si votre équipe doit suivre une tâche, utilisez Tickets.",
            id: "Tiket Perusahaan adalah percakapan dukungan antara perusahaan Anda dan aplikasi, dibuat dari Pusat Bantuan. Tiket internal adalah alat pelacak bagi karyawanmu sendiri, dibuat dari halaman tiket kelompok penjualan dan mengikuti alur kerja kategori. Mereka berbagi beberapa mesin arus kerja tetapi memiliki penonton yang berbeda, hak akses, dan vokalilai status. Jika Anda memerlukan aplikasi untuk memperbaiki masalah akun atau data, gunakan Pusat Bantuan; jika tim Anda perlu untuk melacak tugas, gunakan tiket."
          }
        }
      ]
    },
    {
      slug: "audit-permission-changes",
      question: {
        en: "How do I audit permission changes?",
        vi: "Làm sao kiểm tra thay đổi quyền?",
        es: "¿Cómo audito los cambios de permisos?",
        fr: "Comment puis-je vérifier les changements d'autorisation?",
        id: "Bagaimana aku mengaudit perubahan izin?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Permission Logs from the Authorization group. The log records permission-related changes with the actor and time, so you can answer who granted or removed access. Roles and policies themselves show their current state; the log explains how they got there. If a change is missing, confirm the action actually went through the Permissions page rather than being changed directly in a script or console.",
            vi: "Mở Nhật ký quyền trong nhóm Phân quyền. Nhật ký ghi các thay đổi liên quan đến quyền kèm người thực hiện và thời gian, nên có thể trả lời ai đã cấp hoặc thu quyền. Vai trò và chính sách hiện trạng thái hiện tại; nhật ký giải thích cách chúng đến đó. Nếu thiếu một thay đổi, hãy xác nhận thao tác thực sự đi qua trang Phân quyền thay vì bị sửa trực tiếp trong script hoặc console.",
            es: "Abra Registros de permisos del grupo Autorización. El registro registra los cambios relacionados con los permisos con el actor y la hora, para que pueda responder quién concedió o eliminó el acceso. Los propios roles y políticas muestran su estado actual; el registro explica cómo llegaron allí. Si falta un cambio, confirme que la acción realmente se realizó a través de la página Permisos en lugar de cambiarse directamente en una secuencia de comandos o consola.",
            fr: "Ouvrir les registres de permission du groupe Autorisation. Le journal enregistre les modifications liées à la permission avec l'acteur et le temps, de sorte que vous pouvez répondre qui a accordé ou supprimé l'accès. Les rôles et les politiques eux-mêmes montrent leur état actuel; le journal explique comment ils sont arrivés là. Si une modification est manquante, confirmez que l'action est effectivement passée par la page Permissions plutôt que d'être modifiée directement dans un script ou une console.",
            id: "Buka izin Logs dari kelompok otorisasi. Catatan catatan permissi- terkait perubahan dengan aktor dan waktu, sehingga Anda dapat menjawab yang diberikan atau dihapus akses. Peran dan kebijakan menunjukkan keadaan mereka saat ini; log menjelaskan bagaimana mereka sampai di sana. Jika ada perubahan yang hilang, konfirmasi tindakan sebenarnya melalui halaman Izin daripada berubah langsung dalam skrip atau konsol."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Permission Logs", vi: "Mở Nhật ký quyền" }, path: "company_permission_logs_path" }
          ]
        }
      ]
    },
    {
      slug: "mobile-capabilities",
      question: {
        en: "What can I do in the mobile app?",
        vi: "Tôi có thể làm gì trong ứng dụng di động?",
        es: "¿Qué puedo hacer en la aplicación móvil?",
        fr: "Que puis-je faire dans l'application mobile?",
        id: "Apa yang bisa saya lakukan dalam aplikasi mobile?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The Android app is an employee companion: Home shows today's shift, attendance state, monthly totals, paid-leave balance, and the latest company notice; Profile shows your own record; Attendance shows your month; Payroll is behind a password gate; Operations lists the consoles you can open. You can check in, file an attendance request, sign out, and upload an avatar. Editing company data, documents, and most management pages stay on web.",
            vi: "Ứng dụng Android là bạn đồng hành cho nhân viên: Home hiện ca hôm nay, trạng thái chấm công, tổng tháng, số ngày phép còn lại và tin công ty mới nhất; Profile hiện hồ sơ của bạn; Attendance hiện tháng của bạn; Bảng lương nằm sau cổng mật khẩu; Operations liệt kê các màn hình bạn mở được. Bạn có thể chấm công vào, gửi yêu cầu chấm công, đăng xuất và tải ảnh đại diện. Sửa dữ liệu công ty, tài liệu và hầu hết trang quản lý vẫn ở web.",
            es: "La aplicación de Android es una compañera para los empleados: Inicio muestra el turno de hoy, el estado de asistencia, los totales mensuales, el saldo de las vacaciones pagadas y el último aviso de la empresa; El perfil muestra su propio registro; La asistencia muestra su mes; La nómina está detrás de una puerta con contraseña; Operaciones enumera las consolas que puede abrir. Puede registrarse, presentar una solicitud de asistencia, cerrar sesión y cargar un avatar. La edición de datos, documentos y la mayoría de las páginas de gestión de la empresa permanecen en la web.",
            fr: "L'application Android est un compagnon d'employé: Home montre le quart d'aujourd'hui, l'état de présence, les totaux mensuels, le solde des congés payés, et la dernière note de l'entreprise; Profil montre votre propre record; La présence montre votre mois; Payroll est derrière une porte de mot de passe; Opérations liste les consoles que vous pouvez ouvrir. Vous pouvez vous enregistrer, déposer une demande de présence, vous déconnecter et télécharger un avatar. Modifier les données de l'entreprise, les documents et la plupart des pages de gestion restent sur le Web.",
            id: "Aplikasi Android adalah pendamping karyawan: Home shows hari ini 's shift, kehadiran keadaan, total bulanan, paid- meninggalkan keseimbangan, dan pemberitahuan perusahaan terbaru; Profil menunjukkan catatan Anda sendiri; Kehadiran menunjukkan bulan Anda; Payroll berada di belakang gerbang sandi; Operasi daftar konsol yang dapat Anda buka. Anda dapat memeriksa, mengajukan permintaan kehadiran, keluar, dan mengunggah avatar. Menyunting data perusahaan, dokumen, dan kebanyakan halaman manajemen tetap di web."
          }
        }
      ]
    },
    {
      slug: "mobile-consoles",
      question: {
        en: "Which operation consoles work on mobile?",
        vi: "Những màn hình vận hành nào dùng được trên di động?",
        es: "¿Qué consolas operativas funcionan en dispositivos móviles?",
        fr: "Quelles consoles d'opération fonctionnent sur mobile ?",
        id: "Operasi apa yang berfungsi dengan ponsel?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "POS, Booking, Reception, Store Manager, and Inventory open in the mobile shell and reuse the web console screens, so the behavior and data match the desktop version. The app's Operations tab shows the operations the employee can access, with the matching Open action. The consoles are responsive rather than separate mobile features, so very wide tables still scroll and the phone layout is denser.",
            vi: "POS, Booking, Reception, Store Manager và Inventory mở trong khung di động và dùng lại màn hình web, nên hành vi và dữ liệu khớp bản desktop. Tab Operations của ứng dụng hiện các vận hành nhân viên được truy cập, kèm thao tác Mở tương ứng. Các màn hình là responsive chứ không phải tính năng di động riêng, nên bảng rất rộng vẫn phải cuộn và bố cục điện thoại dày hơn.",
            es: "POS, Reservas, Recepción, Administrador de tienda e Inventario se abren en el shell móvil y reutilizan las pantallas de la consola web, por lo que el comportamiento y los datos coinciden con la versión de escritorio. La pestaña Operaciones de la aplicación muestra las operaciones a las que puede acceder el empleado, con la acción Abrir correspondiente. Las consolas responden en lugar de funciones móviles separadas, por lo que las tablas muy amplias aún se desplazan y el diseño del teléfono es más denso.",
            fr: "POS, Réservation, Réception, Store Manager, et Inventaire ouvert dans le shell mobile et réutiliser les écrans de console Web, de sorte que le comportement et les données correspondent à la version du bureau. L'onglet Opérations de l'application montre les opérations auxquelles l'employé peut accéder, avec l'action ouverte correspondante. Les consoles sont réactives plutôt que des fonctions mobiles séparées, de sorte que les tables très larges défilent encore et la disposition du téléphone est plus dense.",
            id: "POS, Booking, Reseption, Store Manager, dan Inventory terbuka dalam shell mobile dan menggunakan kembali layar konsol web, sehingga perilaku dan data cocok dengan versi desktop. Tab Operasi aplikasi menunjukkan operasi yang dapat diakses oleh karyawan, dengan aksi terbuka yang cocok. Konsol yang responsif daripada terpisah fitur mobile, sehingga tabel yang sangat lebar masih menggulung dan tata letak telepon lebih padat."
          }
        }
      ]
    },
    {
      slug: "mobile-offline-push-language",
      status: "planned",
      question: {
        en: "Does mobile work offline, send push notifications, or support Vietnamese?",
        vi: "Di động có hoạt động ngoại tuyến, gửi thông báo đẩy hoặc hỗ trợ tiếng Việt không?",
        es: "¿El dispositivo móvil funciona sin conexión, envía notificaciones automáticas o es compatible con vietnamita?",
        fr: "Le mobile fonctionne-t-il hors ligne, envoie-t-il des notifications push ou supporte-t-il le vietnamien ?",
        id: "Apakah ponsel bekerja offline, mengirim pemberitahuan push, atau mendukung Vietnam?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "No on all three today. The app has no offline data or sync queue, so a network drop stops the page. It has no push notification permission or push delivery; web notifications stay in the web inbox. The mobile UI is English-only, even though the web app supports English and Vietnamese. These are tracked mobile parity gaps, not settings you can enable.",
            vi: "Cả ba hiện đều chưa. Ứng dụng không có dữ liệu ngoại tuyến hay hàng đợi đồng bộ, nên mất mạng là dừng trang. Ứng dụng không có quyền thông báo đẩy hay dịch vụ gửi thông báo đẩy; thông báo web vẫn nằm trong hộp thư web. Giao diện di động chỉ có tiếng Anh, dù web hỗ trợ tiếng Anh và tiếng Việt. Đây là các khoảng trống đồng bộ di động, không phải cài đặt bạn có thể bật.",
            es: "No a los tres hoy. La aplicación no tiene datos fuera de línea ni cola de sincronización, por lo que una caída de la red detiene la página. No tiene permiso de notificación push ni entrega push; Las notificaciones web permanecen en la bandeja de entrada web. La interfaz de usuario móvil está disponible únicamente en inglés, aunque la aplicación web admite inglés y vietnamita. Estas son brechas de paridad móvil rastreadas, no configuraciones que puedas habilitar.",
            fr: "Pas pour les trois aujourd'hui. L'application n'a pas de données hors ligne ou de file d'attente de synchronisation, donc une goutte réseau arrête la page. Il n'a pas de permission de notification push ou de livraison push; les notifications web restent dans la boîte de réception web. L'interface utilisateur mobile est uniquement en anglais, même si l'application web prend en charge l'anglais et le vietnamien. Ce sont des écarts de parité mobile suivis, pas des paramètres que vous pouvez activer.",
            id: "Tidak untuk ketiganya hari ini. Aplikasi tidak memiliki data luring atau antrian sinkronisasi, sehingga suatu jaringan drop menghentikan halaman. Ini tidak memiliki izin pemberitahuan push atau push pengiriman; pemberitahuan web tetap dalam kotak masuk web. UI adalah Inggris -hanya, meskipun aplikasi web mendukung bahasa Inggris dan Vietnam. Ini dilacak kesenjangan paritas mobile, bukan pengaturan yang dapat Anda aktifkan."
          }
        }
      ]
    },
    {
      slug: "language-and-theme",
      question: {
        en: "How do I switch the interface language and dark mode?",
        vi: "Làm sao đổi ngôn ngữ giao diện và chế độ tối?",
        es: "¿Cómo cambio el idioma de la interfaz y el modo oscuro?",
        fr: "Comment changer le langage d'interface et le mode sombre ?",
        id: "Bagaimana cara mengganti bahasa antar muka dan mode gelap?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use the language button in the header to choose English or Vietnamese; the choice is stored in the browser and the page reloads so every label is re-rendered. Use the moon/sun button for dark mode; the preference is also stored in the browser and applies before the page paints, so there is no flash. Both preferences are per browser profile, not per company account. They apply to the signed-in app, not to the public homepage copy.",
            vi: "Dùng nút ngôn ngữ ở đầu trang để chọn tiếng Anh hoặc tiếng Việt; lựa chọn lưu trong trình duyệt và trang tải lại để mọi nhãn được hiển thị lại. Dùng nút mặt trăng/mặt trời cho chế độ tối; tùy chọn cũng lưu trong trình duyệt và áp dụng trước khi trang vẽ, nên không bị nháy. Cả hai tùy chọn theo hồ sơ trình duyệt, không theo tài khoản công ty. Chúng áp dụng cho ứng dụng đã đăng nhập, không phải nội dung trang chủ công khai.",
            es: "Utilice el botón de idioma en el encabezado para elegir inglés o vietnamita; la elección se almacena en el navegador y la página se recarga para que cada etiqueta se vuelva a representar. Utilice el botón luna/sol para el modo oscuro; la preferencia también se almacena en el navegador y se aplica antes de que se pinte la página, por lo que no hay flash. Ambas preferencias son por perfil de navegador, no por cuenta de empresa. Se aplican a la aplicación en la que se ha iniciado sesión, no a la copia de la página de inicio pública.",
            fr: "Utilisez le bouton langue dans l'en-tête pour choisir l'anglais ou le vietnamien; le choix est stocké dans le navigateur et la page recharge donc chaque étiquette est re-rendue. Utilisez le bouton lune/soleil pour le mode sombre; la préférence est également stockée dans le navigateur et s'applique avant les peintures de la page, donc il n'y a pas de flash. Les deux préférences sont par profil de navigateur, pas par compte entreprise. Ils s'appliquent à l'application signée, pas à la copie de la page d'accueil publique.",
            id: "Gunakan tombol bahasa dalam header untuk memilih bahasa Inggris atau Vietnam; pilihan disimpan dalam peramban dan halaman mengisi ulang sehingga setiap label ditulis ulang. Gunakan tombol bulan / matahari untuk mode gelap; preferensi juga disimpan dalam peramban dan berlaku sebelum cat halaman, sehingga tidak ada flash. Keduanya adalah profil peramban, bukan akun perusahaan. Mereka mengaplikasikan tanda tangan pada aplikasi, bukan pada salinan homepage publik."
          }
        }
      ]
    },
    {
      slug: "time-zones",
      question: {
        en: "Why are times shown differently on operation pages, company pages, and admin?",
        vi: "Vì sao giờ hiển thị khác nhau ở trang vận hành, trang công ty và trang quản trị?",
        es: "¿Por qué los tiempos se muestran de forma diferente en las páginas de operaciones, de empresa y de administración?",
        fr: "Pourquoi les heures sont-elles affichées différemment sur les pages d'exploitation, les pages d'entreprise et l'administration?",
        id: "Mengapa waktu ditampilkan berbeda pada halaman operasi, halaman perusahaan, dan admin?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Times are stored and sent as UTC, then rendered in the clock that owns the context. Operation pages use the branch or warehouse clock, because that is where the work happens; company pages use the company clock; admin pages use UTC. A receipt printed at a branch therefore shows the branch's local time even if the head office is in another time zone. If a time looks off, check the location's timezone before assuming the record is wrong.",
            vi: "Giờ được lưu và gửi dưới dạng UTC, rồi hiển thị theo đồng hồ của ngữ cảnh. Trang vận hành dùng giờ chi nhánh hoặc kho, vì công việc diễn ra ở đó; trang công ty dùng giờ công ty; trang quản trị dùng UTC. Vì vậy biên lai in tại chi nhánh hiện giờ địa phương của chi nhánh kể cả khi trụ sở ở múi giờ khác. Nếu giờ trông sai, hãy kiểm tra múi giờ của địa điểm trước khi cho rằng bản ghi sai.",
            es: "Las horas se almacenan y envían como UTC y luego se representan en el reloj propietario del contexto. Las páginas de operaciones utilizan el reloj de la sucursal o del almacén, porque es allí donde se realiza el trabajo; las páginas de la empresa utilizan el reloj de la empresa; Las páginas de administración usan UTC. Por lo tanto, un recibo impreso en una sucursal muestra la hora local de la sucursal incluso si la oficina central se encuentra en otra zona horaria. Si una hora parece incorrecta, verifique la zona horaria de la ubicación antes de asumir que el registro es incorrecto.",
            fr: "Les temps sont stockés et envoyés comme UTC, puis rendus dans l'horloge qui possède le contexte. Les pages d'exploitation utilisent l'horloge de la succursale ou de l'entrepôt, car c'est là que le travail se produit; les pages de l'entreprise utilisent l'horloge de l'entreprise; les pages administratives utilisent UTC. Un reçu imprimé à une succursale indique donc l'heure locale de la succursale même si le siège social se trouve dans un autre fuseau horaire. Si une heure s'arrête, vérifiez le fuseau horaire de l'endroit avant de supposer que l'enregistrement est erroné.",
            id: "Waktu disimpan dan dikirim sebagai UTC, kemudian diberikan dalam jam yang memiliki konteks. Halaman operasi menggunakan cabang atau jam gudang, karena di situlah pekerjaan terjadi; halaman perusahaan menggunakan jam perusahaan; halaman admin menggunakan UTC. Sebuah tanda terima dicetak pada cabang Oleh karena itu menunjukkan waktu lokal cabang bahkan jika kantor pusat berada di zona waktu lain. Jika waktu melihat off, memeriksa zona waktu lokasi sebelum mengasumsikan catatan salah."
          }
        }
      ]
    }
  ]
}
