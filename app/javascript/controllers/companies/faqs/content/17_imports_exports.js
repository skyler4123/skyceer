export default {
  key: "imports_exports",
  icon: "upload_file",
  title: {
    en: "Imports & exports",
    es: "Importaciones y exportaciones",
    fr: "Importations et exportations",
    id: "Impor & ekspor",
    vi: "Nhập dữ liệu & xuất dữ liệu"
  },
  questions: [
    {
      slug: "importable-tables",
      question: {
        en: "Which tables can I import into?",
        es: "¿A qué tablas puedo importar?",
        fr: "Dans quelles tables puis-je importer ?",
        id: "Meja mana yang bisa kuimpor?",
        vi: "Có thể nhập vào những bảng nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Import only accepts master and reference tables: branches, brands, customer profiles and subprofiles, customers, departments, employee profiles and subprofiles, employees, facilities, products, services, suppliers, and warehouses. It deliberately excludes users, roles, policies, permission logs, platform configuration, orders, invoices, payments, credits, stock movements, documents, and money-bearing memberships. The picker and the backend share the same allowlist, and the backend re-validates every submitted table name.",
            es: "Import only accepts master and reference tables: branches, brands, customer profiles and subprofiles, customers, departments, employee profiles and subprofiles, employees, facilities, products, services, suppliers, and warehouses. It deliberately excludes users, roles, policies, permission logs, platform configuration, orders, invoices, payments, credits, stock movements, documents, and money-bearing memberships. El selector y el backend comparten la misma lista de permitidos y el backend vuelve a validar cada nombre de tabla enviado.",
            fr: "L'importation accepte uniquement les tableaux de référence et de référence : succursales, marques, profils et sous-profils clients, clients, départements, profils et sous-profils employés, employés, installations, produits, services, fournisseurs et entrepôts. Il exclut délibérément les utilisateurs, les rôles, les politiques, les journaux d'autorisation, la configuration de la plateforme, les commandes, les factures, les paiements, les crédits, les mouvements d'actions, les documents et les abonnements portant de l'argent. Le sélectionneur et le moteur partagent la même liste d'autorisation, et le moteur valide à nouveau chaque nom de table soumis.",
            id: "Impor hanya menerima master dan tabel referensi: cabang, merek, profil pelanggan, subprofil, pelanggan, departemen, profil karyawan dan subfiles, karyawan, fasilitas, produk, layanan, pemasok, dan gudang. Ini sengaja mengecualikan pengguna, peran, kebijakan, log, konfigurasi platform, perintah, faktur, pembayaran, kredit, gerakan saham, dokumen, dan penyandang uang. Picker dan backend berbagi allowlist yang sama, dan backend memvalidasi setiap nama tabel yang dimasukkan.",
            vi: "Nhập dữ liệu chỉ nhận bảng chính và tham chiếu: chi nhánh, thương hiệu, hồ sơ và hồ sơ phụ khách hàng, khách hàng, phòng ban, hồ sơ và hồ sơ phụ nhân viên, nhân viên, cơ sở vật chất, sản phẩm, dịch vụ, nhà cung cấp và kho. Công cụ cố ý loại trừ người dùng, vai trò, chính sách, nhật ký quyền, cấu hình nền tảng, đơn hàng, hóa đơn, thanh toán, tín dụng, biến động tồn, tài liệu và membership có tiền. Bộ chọn và backend dùng chung danh sách cho phép, và backend kiểm tra lại mọi tên bảng được gửi."
          }
        }
      ]
    },
    {
      slug: "csv-header-contract",
      question: {
        en: "What must the CSV header look like?",
        es: "¿Cómo debe verse el encabezado CSV?",
        fr: "À quoi doit ressembler l'en-tête CSV?",
        id: "Seperti apa header CSV itu?",
        vi: "Header CSV phải trông như thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Each header must be an exact table field name, such as name, email, price_cents, or a category property display name, such as Skin Type Suitability. Headers are case-sensitive after trimming, a leading byte-order mark is ignored, and raw slot names such as property_string_1 are rejected. Duplicate, empty, and unknown headers fail with the full expected list. System-owned columns such as id, company_id, metadata, and timestamps are excluded; price_cents is the raw amount in the smallest currency unit.",
            es: "Cada encabezado debe ser un nombre de campo de tabla exacto, como nombre, correo electrónico, centavos de precio o un nombre para mostrar de propiedad de categoría, como Idoneidad del tipo de piel. Los encabezados distinguen entre mayúsculas y minúsculas después del recorte, se ignora una marca de orden de bytes inicial y se rechazan los nombres de ranura sin formato, como property_string_1. Los encabezados duplicados, vacíos y desconocidos no muestran la lista completa esperada. Se excluyen las columnas propiedad del sistema, como id, company_id, metadatos y marcas de tiempo; price_cents es el importe bruto en la unidad monetaria más pequeña.",
            fr: "Chaque en-tête doit être un nom de champ de table exact, comme le nom, l'email, le prix cents, ou un nom d'affichage de la propriété de catégorie, comme Skin Type Suitability. Les en-têtes sont sensibles à la casse après le parage, une marque d'octet leader est ignorée, et les noms de fentes brutes comme property string 1 sont rejetés. Les en-têtes dupliqués, vides et inconnus échouent avec la liste complète attendue. Les colonnes appartenant au système telles que id, company id, metadonnées et timestamps sont exclues; price cents est la quantité brute de la plus petite unité monétaire.",
            id: "Setiap header harus berupa nama ruas tabel yang tepat, seperti nama, email, harga _ sen, atau nama tampilan properti kategori, seperti Skin Type Suitbility. Tajuk-sensitif setelah pemangkasan, tanda urutan byte- terkemuka diabaikan, dan nama slot mentah seperti properti _ string _ 1 ditolak. Duplikasi, kosong, dan header tidak diketahui gagal dengan daftar penuh yang diharapkan. Kolom milik Sistem- seperti id, company _ id, metadata, dan penanda waktu tidak termasuk; harga _ cents adalah jumlah mentah dalam satuan mata uang terkecil.",
            vi: "Mỗi header phải là tên trường chính xác của bảng, như name, email, price_cents, hoặc tên hiển thị của thuộc tính danh mục, như Phù hợp loại da. Header phân biệt hoa thường sau khi cắt khoảng trắng, dấu byte-order đầu tệp được bỏ qua, và tên ô thô như property_string_1 bị từ chối. Header trùng, rỗng hoặc không biết sẽ báo lỗi kèm danh sách đầy đủ mong đợi. Các cột do hệ thống sở hữu như id, company_id, metadata và mốc thời gian bị loại; price_cents là số tiền thô theo đơn vị tiền tệ nhỏ nhất."
          }
        }
      ]
    },
    {
      slug: "import-dry-run-approve",
      question: {
        en: "How do dry run, approval, and rollback work?",
        es: "¿Cómo funcionan la ejecución en seco, la aprobación y la reversión?",
        fr: "Comment fonctionne la course à sec, l'approbation et le renversement?",
        id: "Bagaimana menjalankan kering, persetujuan, dan rollback bekerja?",
        vi: "Chạy thử, duyệt và hoàn tác hoạt động thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Upload the file, choose the target table and category, and run the dry run; the app validates the whole file at once and stores the header snapshot, file fingerprints, and row errors. Approval is allowed only when the last dry run passed and still matches the current category fields and the uploaded file. The import then writes the rows in batches, and rollback replays its log to remove what that run created. A failed run is terminal: roll it back and create a new import rather than retrying the same one.",
            es: "Cargue el archivo, elija la tabla y la categoría de destino y ejecute el ensayo; la aplicación valida todo el archivo a la vez y almacena la instantánea del encabezado, las huellas digitales del archivo y los errores de fila. La aprobación se permite solo cuando se aprobó el último ensayo y aún coincide con los campos de la categoría actual y el archivo cargado. Luego, la importación escribe las filas en lotes y la reversión reproduce su registro para eliminar lo que creó esa ejecución. Una ejecución fallida es terminal: retroceda y cree una nueva importación en lugar de volver a intentar la misma.",
            fr: "Téléchargez le fichier, choisissez la table cible et la catégorie, et exécutez l'exécution à sec; l'application valide l'ensemble du fichier à la fois et stocke l'instantané d'en-tête, les empreintes digitales du fichier et les erreurs de ligne. L'approbation n'est autorisée que lorsque le dernier essai à sec est passé et correspond toujours aux champs de la catégorie actuelle et au fichier téléchargé. L'import écrit ensuite les lignes en lots, et runback rejoue son journal pour supprimer ce que cet exécution a créé. Une exécution ratée est terminal : retournez-la et créez une nouvelle importation plutôt que de réessayer la même.",
            id: "Unggah berkas, pilih tabel target dan kategori, dan jalankan proses kering; aplikasi memvalidasi seluruh berkas sekaligus dan menyimpan snapshot header, sidik jari berkas, dan kesalahan baris. Persetujuan hanya diperbolehkan ketika run terakhir melewati dan masih cocok dengan bidang kategori saat ini dan file terunggah. Impor kemudian menulis baris dalam batch, dan rollback memutar ulang log untuk menghapus apa yang dijalankan. Jalankan gagal adalah terminal: gulung kembali dan buat impor baru daripada mengulang yang sama.",
            vi: "Tải tệp lên, chọn bảng đích và danh mục, rồi chạy thử; ứng dụng kiểm tra toàn bộ tệp một lần và lưu ảnh chụp header, dấu nhận diện tệp và lỗi từng dòng. Chỉ được duyệt khi lần chạy thử cuối đã đạt và vẫn khớp trường của danh mục hiện tại cùng tệp đã tải. Việc nhập sau đó ghi từng lô, và hoàn tác phát lại nhật ký để xóa những gì lần đó tạo. Lần chạy lỗi là trạng thái cuối: hãy hoàn tác rồi tạo lần nhập mới thay vì thử lại cùng lần."
          }
        }
      ]
    },
    {
      slug: "export-csv",
      question: {
        en: "How do I export a list to CSV, and why is Export missing on some pages?",
        es: "¿Cómo exporto una lista a CSV y por qué falta Exportar en algunas páginas?",
        fr: "Comment puis-je exporter une liste vers CSV, et pourquoi est-ce que Export manque sur certaines pages?",
        id: "Bagaimana cara mengekspor daftar ke CSV, dan mengapa Ekspor hilang di beberapa halaman?",
        vi: "Làm sao xuất danh sách ra CSV và vì sao một số trang thiếu nút Xuất?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "On an enabled index page, use Export in the header; the app downloads the full filtered set as CSV, not only the visible page. The button is controlled by a Platform-level allowlist, so it appears only on pages the platform has enabled, and a disabled page rejects an export request with an error. The Inventory console has its own export of the current ledger search and filter. Exports are capped by a maximum record count, and a larger request is rejected rather than truncated.",
            es: "En una página de índice habilitada, utilice Exportar en el encabezado; la aplicación descarga el conjunto filtrado completo como CSV, no solo la página visible. El botón está controlado por una lista de permitidos a nivel de plataforma, por lo que aparece solo en las páginas que la plataforma ha habilitado y una página deshabilitada rechaza una solicitud de exportación con un error. La consola de Inventario tiene su propia exportación de la búsqueda y el filtro del libro mayor actual. Las exportaciones están limitadas por un recuento máximo de registros y una solicitud mayor se rechaza en lugar de truncarse.",
            fr: "Sur une page d'index activée, utilisez Exporter dans l'en-tête ; l'application télécharge l'ensemble filtré complet en CSV, pas seulement la page visible. Le bouton est contrôlé par une liste d'autorisation au niveau de la plate-forme, donc il n'apparaît que sur les pages que la plate-forme a activé, et une page désactivée rejette une requête d'exportation avec une erreur. La console d'inventaire a sa propre exportation de la recherche et du filtre du grand livre actuel. Les exportations sont plafonnées par un nombre record maximal, et une demande plus importante est rejetée plutôt que tronquée.",
            id: "Pada halaman indeks yang diaktifkan, gunakan Ekspor di header; aplikasi mengunduh set penuh saringan sebagai CSV, tidak hanya halaman yang terlihat. Tombol ini dikendalikan oleh allowlist level Platform-, sehingga hanya muncul pada halaman platform yang diaktifkan, dan halaman yang dinonaktifkan menolak permintaan ekspor dengan kesalahan. Konsol Inventaris memiliki sendiri ekspor pencarian dan filter buku besar saat ini. Exports dibatasi oleh jumlah rekaman maksimum, dan permintaan yang lebih besar ditolak daripada dipotong.",
            vi: "Trên trang danh sách được bật, dùng Xuất ở đầu trang; ứng dụng tải toàn bộ tập đã lọc dưới dạng CSV, không chỉ trang đang thấy. Nút này do danh sách cho phép cấp nền tảng quyết định, nên chỉ hiện ở trang được bật, và trang bị tắt sẽ từ chối yêu cầu xuất kèm lỗi. Màn hình Inventory có bản xuất riêng của tìm kiếm và bộ lọc sổ kho hiện tại. Việc xuất bị giới hạn số bản ghi tối đa; yêu cầu lớn hơn sẽ bị từ chối thay vì cắt bớt."
          }
        }
      ]
    },
    {
      slug: "export-limit",
      question: {
        en: "Are exports limited?",
        es: "¿Están limitadas las exportaciones?",
        fr: "Les exportations sont-elles limitées?",
        id: "Apakah ekspor terbatas?",
        vi: "Việc xuất dữ liệu có bị giới hạn không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Yes. A generic index export stops at the configured maximum record count and returns an error when the filtered set is larger; narrow the filters or export in smaller periods. The Inventory ledger export is a console-specific file and is not governed by the page allowlist, but it still builds from the current search and filter. Exports are generated from the same records the page shows, so a permission-hidden column or record is not included.",
            es: "Sí. Una exportación de índice genérico se detiene en el recuento máximo de registros configurado y devuelve un error cuando el conjunto filtrado es mayor; reducir los filtros o exportar en períodos más cortos. La exportación del libro mayor de inventario es un archivo específico de la consola y no se rige por la lista de páginas permitidas, pero aún así se construye a partir de la búsqueda y el filtro actuales. Las exportaciones se generan a partir de los mismos registros que muestra la página, por lo que no se incluyen columnas o registros con permisos ocultos.",
            fr: "Oui. Une exportation d'index générique s'arrête au nombre maximal d'enregistrements configuré et renvoie une erreur lorsque le jeu filtré est plus grand; rétrécissez les filtres ou exportez en plus petites périodes. L'exportation de registre d'inventaire est un fichier spécifique à la console et n'est pas régie par la liste d'autorisation de page, mais elle construit toujours à partir de la recherche et du filtre actuels. Les exportations sont générées à partir des mêmes enregistrements que la page affiche, de sorte qu'une colonne ou un enregistrement caché par permission n'est pas inclus.",
            id: "Ya. Suatu ekspor indeks yang generik berhenti pada jumlah rekaman terkonfigurasi maksimum dan mengembalikan sebuah kesalahan ketika set disaring lebih besar; mempersempit penyaring atau ekspor dalam periode yang lebih kecil. ekspor buku kas Inventory adalah file konsole- spesifik dan tidak diatur oleh allowlist halaman, tetapi masih dibangun dari pencarian dan filter saat ini. Export dihasilkan dari catatan yang sama yang ditunjukkan halaman, jadi kolom permisi- tersembunyi atau rekaman tidak termasuk.",
            vi: "Có. Bản xuất danh sách chung dừng ở số bản ghi tối đa đã cấu hình và trả lỗi khi tập đã lọc lớn hơn; hãy thu hẹp bộ lọc hoặc xuất theo giai đoạn nhỏ hơn. Bản xuất sổ kho của Inventory là tệp riêng của màn hình, không theo danh sách cho phép của trang, nhưng vẫn dựng từ tìm kiếm và bộ lọc hiện tại. Bản xuất lấy từ đúng các bản ghi trang hiển thị, nên cột hoặc bản ghi bị ẩn do quyền sẽ không được đưa vào."
          }
        }
      ]
    }
  ]
}
