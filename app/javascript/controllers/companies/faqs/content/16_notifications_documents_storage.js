export default {
  key: "notifications_documents_storage",
  icon: "notifications",
  title: {
    en: "Notifications, documents & storage",
    vi: "Thông báo, tài liệu & lưu trữ",
    es: "Notificaciones, documentos y almacenamiento",
    fr: "Notifications, documents et stockage",
    id: "Pemberitahuan, dokumen & penyimpanan"
  },
  questions: [
    {
      slug: "who-creates-notifications",
      question: {
        en: "What are notifications, and who creates them?",
        vi: "Thông báo là gì và ai tạo?",
        es: "¿Qué son las notificaciones y quién las crea?",
        fr: "Que sont les notifications, et qui les crée?",
        id: "Apakah yang dapat memberitahukanmu tentang hakikatnya dan memberikan gambaran kepadamu tentang kedahsatannya?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Notifications are in-app messages: an operational alert, a system event, or a direct message to one employee. In v1 they are created by the app services and background jobs, not composed by a person in a form. Each notification can target a tag audience or one direct recipient, and the bell shows the unread count in real time. The inbox only shows what the employee is subscribed to or directly addressed.",
            vi: "Thông báo là tin nhắn trong ứng dụng: cảnh báo vận hành, sự kiện hệ thống hoặc tin nhắn trực tiếp cho một nhân viên. Trong v1, chúng do các dịch vụ và tiến trình nền của ứng dụng tạo, không do người dùng soạn trong biểu mẫu. Mỗi thông báo có thể nhắm theo thẻ hoặc một người nhận trực tiếp, và chuông hiện số chưa đọc theo thời gian thực. Hộp thư chỉ hiện thông báo mà nhân viên đã đăng ký hoặc được gửi trực tiếp.",
            es: "Las notificaciones son mensajes dentro de la aplicación: una alerta operativa, un evento del sistema o un mensaje directo a un empleado. En v1, son creados por los servicios de la aplicación y los trabajos en segundo plano, no compuestos por una persona en un formulario. Cada notificación puede dirigirse a una audiencia etiquetada o a un destinatario directo, y la campana muestra el recuento de no leídos en tiempo real. La bandeja de entrada solo muestra a qué está suscrito el empleado o a qué se dirige directamente.",
            fr: "Les notifications sont des messages in-app : une alerte opérationnelle, un événement système ou un message direct à un employé. Dans v1, ils sont créés par les services d'application et les emplois de base, non composés par une personne sous une forme. Chaque notification peut cibler un public de tags ou un destinataire direct, et la cloche montre le nombre non lu en temps réel. La boîte de réception n'indique que ce à quoi l'employé est souscrit ou directement adressé.",
            id: "Pemberitahuan adalah pesan in- app: peringatan operasional, acara sistem, atau pesan langsung ke satu karyawan. Dalam v1 mereka diciptakan oleh layanan aplikasi dan pekerjaan latar belakang, tidak disusun oleh seseorang dalam bentuk. Setiap pemberitahuan dapat menargetkan pendengar tag atau satu penerima langsung, dan bel menunjukkan jumlah yang tidak terbaca secara real time. Kotak masuk hanya menunjukkan apa yang ditulis oleh karyawan secara berlangganan atau langsung dibahas."
          }
        }
      ]
    },
    {
      slug: "notification-tags-subscriptions",
      question: {
        en: "What are notification tags and subscriptions?",
        vi: "Thẻ thông báo và đăng ký nhận là gì?",
        es: "¿Qué son las etiquetas de notificación y las suscripciones?",
        fr: "Que sont les étiquettes de notification et les abonnements?",
        id: "Apa tanda pemberitahuan dan langganan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A notification tag is a topic such as Imports, Attendance, or a specific operation. A tag appointment attaches a notification to that topic, and an employee's subscription decides whether the tag's messages appear in their inbox. Direct-recipient notifications bypass tags and always reach the named employee. Use tags for broadcasts and direct recipients for one-person alerts such as a host or parcel notice.",
            vi: "Thẻ thông báo là một chủ đề như Nhập dữ liệu, Chấm công hoặc một vận hành cụ thể. Liên kết thẻ gắn thông báo vào chủ đề, và đăng ký của nhân viên quyết định thông báo của thẻ có hiện trong hộp thư hay không. Thông báo gửi trực tiếp bỏ qua thẻ và luôn đến đúng người. Dùng thẻ cho tin phát chung và người nhận trực tiếp cho cảnh báo một người như lễ tân hoặc bưu phẩm.",
            es: "Una etiqueta de notificación es un tema como Importaciones, Asistencia o una operación específica. A tag appointment attaches a notification to that topic, and an employee's subscription decides whether the tag's messages appear in their inbox. Las notificaciones al destinatario directo omiten las etiquetas y siempre llegan al empleado designado. Utilice etiquetas para transmisiones y destinatarios directos para alertas de una sola persona, como un aviso de anfitrión o de paquete.",
            fr: "Une étiquette de notification est un sujet comme Importations, Présence, ou une opération spécifique. Un rendez-vous d'étiquette joint une notification à ce sujet, et l'abonnement d'un employé décide si les messages de l'étiquette apparaissent dans leur boîte de réception. Les notifications directes des bénéficiaires contournent les balises et atteignent toujours l'employé nommé. Utiliser des balises pour les émissions et des destinataires directs pour les alertes d'une personne comme un avis d'hôte ou de colis.",
            id: "Tanda pemberitahuan adalah topik seperti Imports, Attendance, atau operasi khusus. Sebuah janji tag menempel pemberitahuan ke topik itu, dan langganan karyawan memutuskan apakah pesan tag muncul dalam inbox mereka. Direct- penerima pemberitahuan tag bypass dan selalu mencapai karyawan bernama. Gunakan tag untuk siaran dan penerima langsung untuk pemberitahuan satu-orang seperti host atau paket."
          }
        }
      ]
    },
    {
      slug: "mark-notifications-read",
      question: {
        en: "How do I mark notifications read?",
        vi: "Làm sao đánh dấu thông báo đã đọc?",
        es: "¿Cómo marco las notificaciones como leídas?",
        fr: "Comment puis-je noter les notifications lues?",
        id: "Bagaimana saya menandai pemberitahuan dibaca?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open a notification and it is marked read for you; the inbox also offers Mark all read. Read state is stored per employee, so one person reading a broadcast does not mark it read for everyone. The bell badge is the unread count for your subscriptions and direct messages, and it refreshes on navigation and through the notification socket. There is no email or mobile push copy of the same message.",
            vi: "Mở một thông báo sẽ đánh dấu đã đọc cho bạn; hộp thư cũng có Đánh dấu tất cả đã đọc. Trạng thái đã đọc lưu theo từng nhân viên, nên một người đọc tin phát chung không đánh dấu thay cho mọi người. Huy hiệu chuông là số chưa đọc của các đăng ký và tin trực tiếp, được làm mới khi chuyển trang và qua socket thông báo. Không có bản email hay push di động của cùng tin nhắn.",
            es: "Abra una notificación y quedará marcada como leída para usted; la bandeja de entrada también ofrece Marcar todo como leído. El estado de lectura se almacena por empleado, por lo que una persona que lee una transmisión no la marca como leída para todos. The bell badge is the unread count for your subscriptions and direct messages, and it refreshes on navigation and through the notification socket. No hay ninguna copia push del mismo mensaje por correo electrónico o móvil.",
            fr: "Ouvrez une notification et elle est marquée lue pour vous; la boîte de réception offre également Mark tout lu. L'état de lecture est stocké par employé, de sorte qu'une personne qui lit une émission ne la marque pas pour tout le monde. Le badge cloche est le compte non lu pour vos abonnements et messages directs, et il se rafraîchit sur la navigation et à travers la prise de notification. Il n'y a pas d'email ou de copie push mobile du même message.",
            id: "Buka pemberitahuan dan itu ditandai dibaca untuk Anda; inbox juga menawarkan Mark semua baca. Read state disimpan per karyawan, jadi satu orang membaca siaran tidak menandai itu dibaca untuk semua orang. Lencana bel adalah jumlah yang belum dibaca untuk langganan dan pesan langsung, dan ini menyegarkan pada navigasi dan melalui soket pemberitahuan. Tidak ada email atau salinan push mobile dari pesan yang sama."
          }
        }
      ]
    },
    {
      slug: "documents-and-delivery",
      question: {
        en: "What is a Document, and how does it reach employees?",
        vi: "Tài liệu là gì và đến tay nhân viên thế nào?",
        es: "¿Qué es un Documento y cómo llega a los empleados?",
        fr: "Qu'est-ce qu'un document et comment le joindre aux employés?",
        id: "Apa itu Dokumen, dan bagaimana mencapai karyawan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A Document is a company-scoped policy, guide, notice, or announcement with a markdown body and optional attachments. You assign it to employees through document-employee appointments, so the same document appears in their document list. A published announcement also appears on the mobile Home as the latest company notice. Documents do not send email; the employee sees them in the app.",
            vi: "Tài liệu là chính sách, hướng dẫn, thông báo hoặc tin nội bộ của công ty với nội dung markdown và tệp đính kèm tùy chọn. Bạn gán tài liệu cho nhân viên qua liên kết tài liệu-nhân viên, nên cùng tài liệu xuất hiện trong danh sách của họ. Thông báo đã xuất bản cũng xuất hiện trên Home di động như tin công ty mới nhất. Tài liệu không gửi email; nhân viên xem trong ứng dụng.",
            es: "Un documento es una política, guía, aviso o anuncio del ámbito de la empresa con un cuerpo de rebajas y archivos adjuntos opcionales. Se asigna a los empleados a través de citas de documento-empleado, por lo que el mismo documento aparece en su lista de documentos. Un anuncio publicado también aparece en el Home móvil como último aviso de la empresa. Los documentos no se envían por correo electrónico; el empleado los ve en la aplicación.",
            fr: "Un document est une politique, un guide, un avis ou une annonce d'entreprise avec un corps de balisage et des pièces jointes facultatives. Vous l'attribuez aux employés par le biais de nominations document-employé, donc le même document apparaît dans leur liste de documents. Une annonce publiée apparaît également sur le mobile Home comme le dernier avis de l'entreprise. Les documents n'envoient pas de courriel; l'employé les voit dans l'application.",
            id: "Dokumen adalah kebijakan company- scoped, panduan, pemberitahuan, atau pengumuman dengan tubuh markdown dan lampiran opsional. Anda menugaskannya kepada karyawan melalui janji kerja dokumen, jadi dokumen yang sama muncul dalam daftar dokumen mereka. Sebuah pengumuman yang diterbitkan juga muncul di ponsel Rumah sebagai pemberitahuan perusahaan terbaru. Dokumen tidak mengirim email; karyawan melihat mereka di aplikasi."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Documents", vi: "Mở Tài liệu" }, path: "company_documents_path" }
          ]
        }
      ]
    },
    {
      slug: "document-statuses",
      question: {
        en: "What do document draft/published/archived mean?",
        vi: "Trạng thái nháp/đã xuất bản/lưu trữ của tài liệu có ý nghĩa gì?",
        es: "¿Qué significa documento borrador/publicado/archivado?",
        fr: "Que signifie l'ébauche/la publication/l'archive du document?",
        id: "Apa arti rancangan dokumen / diterbitkan / diarsipkan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Draft is work in progress and is not the default view for employees. Published is visible to the assigned employees and can surface on mobile as an announcement. Archived is kept for history but removed from the active reading list. The documents index defaults to published unless you choose another status, so an unpublished draft can look missing until you change the filter.",
            vi: "Nháp là bản đang làm và không phải chế độ xem mặc định cho nhân viên. Đã xuất bản là hiển thị cho nhân viên được gán và có thể hiện trên di động như thông báo. Lưu trữ là giữ để tra cứu nhưng bỏ khỏi danh sách đọc đang hoạt động. Danh sách tài liệu mặc định lọc đã xuất bản trừ khi bạn chọn trạng thái khác, nên bản nháp chưa xuất bản có thể trông như bị thiếu cho đến khi đổi bộ lọc.",
            es: "El borrador es un trabajo en progreso y no es la vista predeterminada para los empleados. Lo publicado es visible para los empleados asignados y puede aparecer en el móvil como un anuncio. Archivado se conserva para el historial pero se elimina de la lista de lectura activa. The documents index defaults to published unless you choose another status, so an unpublished draft can look missing until you change the filter.",
            fr: "L'ébauche est en cours et n'est pas la vue par défaut pour les employés. Publié est visible pour les employés assignés et peut apparaître sur mobile comme une annonce. Archivé est conservé pour l'historique mais retiré de la liste de lecture active. L'index des documents par défaut à publier à moins que vous choisissez un autre statut, donc un brouillon non publié peut sembler manquant jusqu'à ce que vous changez le filtre.",
            id: "Draft sedang dalam proses dan bukan pandangan baku bagi karyawan. Published terlihat oleh karyawan yang ditugaskan dan dapat muncul di permukaan sebagai pengumuman. Arsip disimpan untuk sejarah tapi dihapus dari daftar bacaan aktif. Indeks dokumen yang akan diterbitkan kecuali Anda memilih status lain, sehingga draft yang belum diterbitkan dapat terlihat hilang sampai Anda mengubah filter."
          }
        }
      ]
    },
    {
      slug: "folders-and-files",
      question: {
        en: "What are Folders and StoredFiles?",
        vi: "Thư mục và Tệp lưu trữ là gì?",
        es: "¿Qué son las carpetas y los archivos almacenados?",
        fr: "Qu'est-ce que les dossiers et les fichiers stockés?",
        id: "Apa itu Folders and StoredFiles?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Folders are company-wide containers, and a root folder acts like a bucket; files live inside a folder, never at the root. A stored file keeps the file, its size, extension, file type, and an optional link to a record such as an invoice or purchase. You can upload, download, and delete files with the normal folder permissions. Folder names are unique within the same parent, and a folder cannot be deleted while it contains files or child folders.",
            vi: "Thư mục là vùng chứa trong công ty, và thư mục gốc hoạt động như một bucket; tệp nằm trong thư mục, không bao giờ ở gốc. Tệp lưu trữ giữ tệp, kích thước, phần mở rộng, loại tệp và liên kết tùy chọn đến bản ghi như hóa đơn hoặc đơn mua. Bạn có thể tải lên, tải xuống và xóa tệp theo quyền thư mục thông thường. Tên thư mục là duy nhất trong cùng thư mục cha, và không thể xóa thư mục khi còn tệp hoặc thư mục con.",
            es: "Las carpetas son contenedores para toda la empresa y una carpeta raíz actúa como un depósito; Los archivos viven dentro de una carpeta, nunca en la raíz. Un archivo almacenado conserva el archivo, su tamaño, extensión, tipo de archivo y un enlace opcional a un registro como una factura o una compra. Puede cargar, descargar y eliminar archivos con los permisos de carpeta normales. Los nombres de las carpetas son únicos dentro de la misma carpeta principal y no se puede eliminar una carpeta mientras contenga archivos o carpetas secundarias.",
            fr: "Les dossiers sont des conteneurs à l'échelle de l'entreprise, et un dossier racine agit comme un seau; les fichiers vivent dans un dossier, jamais à la racine. Un fichier stocké conserve le fichier, sa taille, son extension, son type de fichier et un lien optionnel vers un enregistrement tel qu'une facture ou un achat. Vous pouvez télécharger, télécharger et supprimer des fichiers avec les permissions normales du dossier. Les noms de dossiers sont uniques au sein du même parent, et un dossier ne peut pas être supprimé alors qu'il contient des fichiers ou des dossiers enfants.",
            id: "Folder adalah wadah companywide, dan sebuah folder root bertindak seperti ember; berkas hidup di dalam folder, tidak pernah di akar. Berkas tersimpan menyimpan berkas, ukuran, ekstensi, tipe berkas, dan link opsional ke catatan seperti faktur atau pembelian. Anda dapat mengunggah, mengunduh, dan menghapus berkas dengan izin folder normal. Nama folder unik dalam induk yang sama, dan sebuah folder tidak dapat dihapus ketika memuat berkas atau folder anak."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Folders", vi: "Mở Thư mục" }, path: "company_folders_path" }
          ]
        }
      ]
    },
    {
      slug: "file-types-and-limits",
      question: {
        en: "Which file types and sizes are allowed, and why can’t I delete a folder?",
        vi: "Cho phép những loại và kích thước tệp nào, và vì sao không xóa được thư mục?",
        es: "¿Qué tipos y tamaños de archivos están permitidos y por qué no puedo eliminar una carpeta?",
        fr: "Quels types de fichiers et tailles sont autorisés, et pourquoi puis-je supprimer un dossier ?",
        id: "Jenis berkas dan ukuran mana yang diijinkan, dan mengapa saya tidak dapat menghapus folder?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Images can be up to 10 MB; PDFs and Office files up to 20 MB; text and CSV up to 5 MB; archives up to 50 MB. The file type must be on the allowlist, so renaming an unsupported file does not make it uploadable. A folder with any file or child folder is protected from deletion to keep the storage audit honest; empty it first, then delete it. Deleting a file removes its stored data in the background.",
            vi: "Ảnh tối đa 10 MB; PDF và tệp Office tối đa 20 MB; văn bản và CSV tối đa 5 MB; tệp nén tối đa 50 MB. Loại tệp phải nằm trong danh sách cho phép, nên đổi tên tệp không được hỗ trợ sẽ không làm tệp tải lên được. Thư mục còn tệp hoặc thư mục con được bảo vệ khỏi xóa để giữ kiểm tra lưu trữ trung thực; hãy làm trống trước rồi xóa. Xóa tệp sẽ gỡ dữ liệu đã lưu trong nền.",
            es: "Las imágenes pueden tener hasta 10 MB; Archivos PDF y Office de hasta 20 MB; texto y CSV hasta 5 MB; archivos de hasta 50 MB. El tipo de archivo debe estar en la lista de permitidos, por lo que cambiar el nombre de un archivo no compatible no significa que se pueda cargar. Una carpeta con cualquier archivo o carpeta secundaria está protegida contra eliminación para mantener honesta la auditoría de almacenamiento; vacíelo primero y luego elimínelo. Al eliminar un archivo, se eliminan los datos almacenados en segundo plano.",
            fr: "Les images peuvent être jusqu'à 10 Mo; PDF et fichiers Office jusqu'à 20 Mo; texte et CSV jusqu'à 5 Mo; archives jusqu'à 50 Mo. Le type de fichier doit être sur la liste d'autorisation, de sorte que le renommage d'un fichier non pris en charge ne le rend pas téléchargeable. Un dossier avec un fichier ou un dossier enfant est protégé contre la suppression pour garder l'audit de stockage honnête; videz-le d'abord, puis supprimez-le. Supprimer un fichier supprime ses données stockées en arrière-plan.",
            id: "Gambar dapat mencapai 10 MB; PDFs dan Kantor file hingga 20 MB; teks dan CSV hingga 5 MB; arsip hingga 50 MB. Tipe berkas mesti berada di allowlist, jadi mengganti nama berkas yang tak didukung tidak membuatnya dapat uploadable. Folder dengan folder berkas atau folder anak dilindungi dari penghapusan untuk menjaga audit penyimpanan jujur; kosongkan dulu, lalu hapus. Menghapus berkas menghapus data yang tersimpan di latar belakang."
          }
        }
      ]
    },
    {
      slug: "storage-billing",
      question: {
        en: "Is storage billed or quota-limited?",
        vi: "Lưu trữ có bị tính phí hoặc giới hạn hạn mức không?",
        es: "¿El almacenamiento se factura o tiene una cuota limitada?",
        fr: "L'entreposage est-il facturé ou limité aux quotas?",
        id: "Apakah penyimpanan ditagih atau kuota terbatas?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Yes, storage is billed by the day, but there is no company quota or versioning. The first 250 MB is free. Once a day the app counts your stored files and deducts 100 credits for each GB above the free 250 MB, rounded down to whole credits — so 510 MB in storage costs 25 credits per day. The deduction uses plan credits first, then promo credits, then main credits, and it appears on the Usage page. Per-file size limits and the file-type allowlist still apply, and the storage statistics numbers are kept for an hour, so they can lag after an upload or deletion.",
            vi: "Có, lưu trữ được tính phí theo ngày, nhưng chưa có hạn mức công ty hay phiên bản tệp. 250 MB đầu tiên được miễn phí. Mỗi ngày, ứng dụng đếm các tệp đã lưu và trừ 100 tín dụng cho mỗi GB vượt quá 250 MB miễn phí, làm tròn xuống thành tín dụng nguyên — vì vậy lưu trữ 510 MB tốn 25 tín dụng mỗi ngày. Tín dụng được trừ từ tín dụng gói trước, rồi tín dụng khuyến mãi, rồi tín dụng chính, và khoản trừ này hiện trên trang Sử dụng. Giới hạn dung lượng từng tệp và danh sách loại tệp cho phép vẫn áp dụng; số liệu ở trang thống kê lưu trữ được giữ trong một giờ nên có thể chậm sau khi tải lên hoặc xóa tệp.",
            es: "Sí, el almacenamiento se factura por día, pero no hay cuota de empresa ni control de versiones. Los primeros 250 MB son gratuitos. Once a day the app counts your stored files and deducts 100 credits for each GB above the free 250 MB, rounded down to whole credits — so 510 MB in storage costs 25 credits per day. La deducción utiliza primero los créditos del plan, luego los créditos promocionales, luego los créditos principales y aparece en la página Uso. Per-file size limits and the file-type allowlist still apply, and the storage statistics numbers are kept for an hour, so they can lag after an upload or deletion.",
            fr: "Oui, le stockage est facturé le jour même, mais il n'y a pas de quota d'entreprise ni de version. Les 250 premiers Mo sont gratuits. Une fois par jour, l'application compte vos fichiers stockés et déduit 100 crédits pour chaque Go au-dessus des 250 Mo gratuits, arrondis à des crédits entiers — donc 510 Mo en stockage coûte 25 crédits par jour. La déduction utilise les crédits de régime d'abord, puis les crédits promotionnels, puis les crédits principaux, et elle apparaît sur la page d'utilisation. Les limites de taille par fichier et la liste d'autorisation de type fichier s'appliquent toujours, et les numéros de statistiques de stockage sont conservés pendant une heure, de sorte qu'ils peuvent prendre du retard après un téléchargement ou une suppression.",
            id: "Ya, penyimpanan ditagih oleh hari, tapi tidak ada kuota perusahaan atau versi. 250 MB pertama gratis. Suatu hari aplikasi menghitung berkas tersimpan Anda dan mengurangi 100 kredit untuk setiap GB di atas 250 MB gratis, dibulatkan ke seluruh kredit - jadi 510 MB dalam biaya penyimpanan 25 kredit per hari. Deduksi menggunakan kredit rencana pertama, kemudian kredit promo, kemudian kredit utama, dan muncul pada halaman Penggunaan. Batas ukuran berkas dan allowlist tipe berkas masih berlaku, dan nomor statistik penyimpanan disimpan selama satu jam, sehingga mereka dapat lag setelah upload atau penghapusan."
          }
        }
      ]
    }
  ]
}
