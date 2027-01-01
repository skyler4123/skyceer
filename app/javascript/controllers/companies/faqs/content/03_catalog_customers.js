export default {
  key: "catalog_customers",
  icon: "inventory_2",
  title: {
    en: "Catalog, categories & customers",
    vi: "Danh mục, danh mục phân loại & khách hàng",
    es: "Catálogo, categorías y clientes",
    fr: "Catalogue, catégories et clients",
    id: "Katalog, kategori & pelanggan"
  },
  questions: [
    {
      slug: "product-versus-service",
      question: {
        en: "What is the difference between a product and a service?",
        vi: "Sự khác nhau giữa sản phẩm và dịch vụ là gì?",
        es: "¿Cuál es la diferencia entre un producto y un servicio?",
        fr: "Quelle est la différence entre un produit et un service?",
        id: "Apa perbedaan antara produk dan layanan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A product is a physical or stocked item: it has stock rows per warehouse, can be received, transferred, adjusted, and consumed by a sale. A service is work you sell without a stock ledger: a consultation, treatment, repair, or rental, priced in the catalog and sold through POS or a booking. Both can be searched, categorized, and given dynamic properties, but only products appear in the warehouse ledger and stock counts.",
            vi: "Sản phẩm là mặt hàng vật lý hoặc có tồn kho: có dòng tồn theo từng kho, có thể nhập, chuyển, điều chỉnh và bị trừ khi bán. Dịch vụ là công việc bán không có sổ kho: tư vấn, điều trị, sửa chữa hoặc cho thuê, được định giá trong danh mục và bán qua POS hoặc lịch đặt. Cả hai đều có thể tìm kiếm, phân loại và gắn thuộc tính động, nhưng chỉ sản phẩm xuất hiện trong sổ kho và số lượng tồn.",
            es: "Un producto es un artículo físico o en stock: tiene filas de stock por almacén, puede ser recibido, transferido, ajustado y consumido mediante una venta. Un servicio es un trabajo que se vende sin libro de existencias: una consulta, un tratamiento, una reparación o un alquiler, cotizado en catálogo y vendido a través de TPV o reserva. Ambos pueden buscarse, categorizarse y recibir propiedades dinámicas, pero solo los productos aparecen en el libro mayor del almacén y en el recuento de existencias.",
            fr: "Un produit est un article physique ou stocké : il a des rangées de stocks par entrepôt, peut être reçu, transféré, ajusté et consommé par une vente. Un service est un travail que vous vendez sans grand livre : consultation, traitement, réparation ou location, prix dans le catalogue et vendu via POS ou une réservation. Les deux peuvent être recherchés, classés et donnés des propriétés dynamiques, mais seuls les produits apparaissent dans le registre d'entrepôt et le dénombrement des stocks.",
            id: "Produk adalah barang fisik atau stok: memiliki baris saham per gudang, dapat diterima, ditransfer, disesuaikan, dan dikonsumsi oleh penjualan. Sebuah layanan adalah pekerjaan yang Anda jual tanpa buku besar saham: konsultasi, perawatan, perbaikan, atau sewa, harga dalam katalog dan dijual melalui POS atau pemesanan. Keduanya dapat dicari, dikategorikan, dan diberikan sifat dinamis, tetapi hanya produk yang muncul di gudang buku besar dan jumlah saham."
          }
        }
      ]
    },
    {
      slug: "price-versus-cost",
      question: {
        en: "How do price and cost affect sales and margin reports?",
        vi: "Giá bán và giá vốn ảnh hưởng đến báo cáo bán hàng và lợi nhuận thế nào?",
        es: "¿Cómo afectan el precio y el costo a los informes de ventas y márgenes?",
        fr: "Comment les prix et les coûts influent-ils sur les ventes et les rapports de marge?",
        id: "Bagaimana harga dan biaya mempengaruhi penjualan dan margin laporan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Price is what the customer pays; it is stored on the product or service and used by POS and order lines. Cost is what the item costs you; it is optional, but it is the input for gross profit, margin, and cost coverage in Dashboard and Analytics. When costs are missing, margin is shown as blank rather than zero, and the cost-coverage indicator explains how much of the revenue has known cost. Filling costs for your best-selling items gives the most useful margin picture first.",
            vi: "Giá bán là số tiền khách trả; giá này lưu trên sản phẩm hoặc dịch vụ và được POS cùng các dòng đơn hàng dùng. Giá vốn là chi phí bạn bỏ ra; không bắt buộc, nhưng là đầu vào cho lợi nhuận gộp, biên lợi nhuận và độ phủ giá vốn trên Bảng điều khiển và Phân tích. Khi thiếu giá vốn, biên lợi nhuận hiển thị trống thay vì 0, và chỉ báo độ phủ giá vốn cho biết bao nhiêu phần doanh thu đã có giá vốn. Nhập giá vốn cho các mặt hàng bán chạy trước sẽ cho bức tranh lợi nhuận hữu ích nhất.",
            es: "El precio es lo que paga el cliente; se almacena en el producto o servicio y lo utilizan los puntos de venta y las líneas de pedido. El costo es lo que le cuesta el artículo; Es opcional, pero es la entrada para la ganancia bruta, el margen y la cobertura de costos en Dashboard and Analytics. Cuando faltan costos, el margen se muestra en blanco en lugar de cero, y el indicador de cobertura de costos explica qué parte de los ingresos tiene un costo conocido. Los costos de llenado de sus artículos más vendidos brindan primero la imagen de margen más útil.",
            fr: "Le prix est ce que le client paie; il est stocké sur le produit ou le service et utilisé par POS et lignes de commande. Le coût est ce que l'article vous coûte; il est facultatif, mais c'est l'intrant pour le bénéfice brut, la marge et la couverture des coûts dans Dashboard et Analytics. Lorsque les coûts sont manquants, la marge est affichée en blanc plutôt qu'en zéro, et l'indicateur de recouvrement des coûts explique combien les revenus ont connu le coût. Les frais de remplissage de vos articles les plus vendus donnent d'abord la marge la plus utile.",
            id: "Harga adalah apa yang pelanggan bayar; itu disimpan pada produk atau layanan dan digunakan oleh POS dan baris ketertiban. Biaya adalah harga barang yang Anda bayar; itu opsional, tetapi merupakan masukan untuk keuntungan, margin, dan cakupan biaya dalam Dashboard dan Analytics. Ketika biaya hilang, margin ditampilkan sebagai kosong daripada nol, dan indikator camparan biaya menjelaskan berapa banyak pendapatan yang diketahui biaya. Biaya pengisian untuk penjualan terbaik Anda item memberikan yang paling berguna margin gambar pertama."
          }
        }
      ]
    },
    {
      slug: "what-is-a-category",
      question: {
        en: "What is a category, and why does every record need one?",
        vi: "Danh mục phân loại là gì và vì sao mọi bản ghi đều cần một danh mục?",
        es: "¿Qué es una categoría y por qué cada registro necesita una?",
        fr: "Qu'est-ce qu'une catégorie, et pourquoi chaque dossier en a-t-il besoin?",
        id: "Apa itu kategori, dan mengapa setiap rekaman membutuhkannya?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A category is a node that classifies records of one resource: products, services, customers, employees, branches, and others. It owns two things that make the record usable: the dynamic property mapping (which extra fields mean what) and the table configuration (which columns and filters the list shows). A record without a category would have no defined extra fields and no list layout, so the app requires one. The same category cannot be reused across different resources.",
            vi: "Danh mục phân loại là một nút phân loại bản ghi của một tài nguyên: sản phẩm, dịch vụ, khách hàng, nhân viên, chi nhánh và các tài nguyên khác. Danh mục sở hữu hai thứ giúp bản ghi dùng được: ánh xạ thuộc tính động (trường phụ nào có ý nghĩa gì) và cấu hình bảng (cột và bộ lọc nào hiển thị). Bản ghi không có danh mục sẽ không có trường phụ được định nghĩa và không có bố cục danh sách, nên ứng dụng bắt buộc phải có. Không thể dùng lại cùng một danh mục cho tài nguyên khác.",
            es: "Una categoría es un nodo que clasifica registros de un recurso: productos, servicios, clientes, empleados, sucursales y otros. Posee dos cosas que hacen que el registro sea utilizable: la asignación de propiedades dinámicas (qué significan los campos adicionales) y la configuración de la tabla (qué columnas y filtros muestra la lista). Un registro sin categoría no tendría campos adicionales definidos ni diseño de lista, por lo que la aplicación requiere una. La misma categoría no se puede reutilizar en diferentes recursos.",
            fr: "Une catégorie est un nœud qui classe les dossiers d'une ressource : produits, services, clients, employés, succursales, etc. Il possède deux éléments qui rendent l'enregistrement utilisable : la cartographie dynamique des propriétés (qui signifie ce que des champs supplémentaires) et la configuration de la table (qui affiche les colonnes et les filtres de la liste). Un enregistrement sans catégorie n'aurait pas de champs supplémentaires définis et aucune mise en page de liste, donc l'application nécessite un. La même catégorie ne peut être réutilisée sur différentes ressources.",
            id: "Kategori adalah node yang mengklasifikasikan catatan dari satu sumber daya: produk, layanan, pelanggan, karyawan, cabang, dan lainnya. Ini memiliki dua hal yang membuat rekaman dapat digunakan: pemetaan properti dinamis (bidang ekstra berarti apa) dan konfigurasi tabel (kolom dan penyaring list show). Sebuah catatan tanpa kategori tidak akan memiliki field ekstra didefinisikan dan tidak ada tata letak daftar, sehingga aplikasi membutuhkan satu. Kategori yang sama tidak dapat digunakan kembali di berbagai sumber daya."
          }
        }
      ]
    },
    {
      slug: "dynamic-properties",
      question: {
        en: "How do dynamic properties let me add my own fields?",
        vi: "Thuộc tính động giúp tôi thêm trường riêng như thế nào?",
        es: "¿Cómo me permiten las propiedades dinámicas agregar mis propios campos?",
        fr: "Comment les propriétés dynamiques me permettent-elles d'ajouter mes propres champs ?",
        id: "Bagaimana sifat dinamis membiarkan saya menambahkan bidang saya sendiri?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Each category has a property mapping: a list of typed extra fields. You choose the meaning and the type — text, whole number, decimal, yes/no, or date and time — and the app assigns the field automatically. Two categories of the same resource can therefore show different fields without a database change. The available fields are finite, and blank values are allowed; the type rule is enforced on save.",
            vi: "Mỗi danh mục có một ánh xạ thuộc tính: danh sách các trường phụ có kiểu dữ liệu. Bạn chọn ý nghĩa và kiểu — văn bản, số nguyên, số thập phân, có/không, hoặc ngày giờ — và ứng dụng tự gán trường. Vì vậy hai danh mục của cùng một tài nguyên có thể hiển thị trường khác nhau mà không cần đổi cơ sở dữ liệu. Số trường khả dụng có giới hạn, giá trị trống được phép, và quy tắc kiểu dữ liệu được kiểm tra khi lưu.",
            es: "Cada categoría tiene una asignación de propiedades: una lista de campos adicionales escritos. Tú eliges el significado y el tipo (texto, número entero, decimal, sí/no o fecha y hora) y la aplicación asigna el campo automáticamente. Por lo tanto, dos categorías del mismo recurso pueden mostrar campos diferentes sin un cambio en la base de datos. Los campos disponibles son finitos y se permiten valores en blanco; la regla de tipo se aplica al guardar.",
            fr: "Chaque catégorie possède une cartographie de propriété : une liste de champs supplémentaires tapés. Vous choisissez le sens et le type — texte, nombre entier, décimale, oui/non, ou date et heure — et l'application assigne automatiquement le champ. Deux catégories de la même ressource peuvent donc afficher des champs différents sans changement de base de données. Les champs disponibles sont finis et des valeurs vides sont autorisées; la règle de type est appliquée lors de l'enregistrement.",
            id: "Setiap kategori memiliki pemetaan properti: daftar ruas ekstra diketik. Anda memilih makna dan tipe - teks, seluruh nomor, desimal, ya / tidak, atau tanggal dan waktu - dan aplikasi yang diberikan secara otomatis. Dua kategori sumber daya yang sama dapat menunjukkan bidang yang berbeda tanpa perubahan basis data. Ruas yang tersedia terbatas, dan nilai kosong diijinkan; aturan tipe dijalankan pada menyimpan."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Dynamic Properties", vi: "Mở Thuộc tính động" }, path: "company_property_mappings_path" }
          ]
        }
      ]
    },
    {
      slug: "columns-and-filters",
      question: {
        en: "How do I choose the columns and filters in a list?",
        vi: "Làm sao chọn cột và bộ lọc trong một danh sách?",
        es: "¿Cómo elijo las columnas y filtros de una lista?",
        fr: "Comment puis-je choisir les colonnes et les filtres dans une liste?",
        id: "Bagaimana saya memilih kolom dan filter dalam daftar?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The list layout is owned by the category's table configuration. Open Dynamic Tables, choose the category and resource, then set which standard and dynamic columns are visible, their order, and which columns can be searched or filtered. The index page always opens on the first category unless you switch it, so make sure that first category has data and a useful layout. Table Config Logs keep a history of changes if a column disappears unexpectedly.",
            vi: "Bố cục danh sách do cấu hình bảng của danh mục quyết định. Mở Bảng động, chọn danh mục và tài nguyên, sau đó đặt cột chuẩn và cột động nào hiển thị, thứ tự, và cột nào được tìm kiếm hoặc lọc. Trang danh sách luôn mở ở danh mục đầu tiên trừ khi bạn chuyển, nên hãy bảo đảm danh mục đầu tiên có dữ liệu và bố cục hữu ích. Nhật ký cấu hình bảng lưu lịch sử thay đổi nếu một cột biến mất bất ngờ.",
            es: "El diseño de la lista pertenece a la configuración de la tabla de la categoría. Abra Tablas dinámicas, elija la categoría y el recurso, luego establezca qué columnas estándar y dinámicas son visibles, su orden y qué columnas se pueden buscar o filtrar. La página de índice siempre se abre en la primera categoría a menos que la cambie, así que asegúrese de que la primera categoría tenga datos y un diseño útil. Los registros de configuración de tabla mantienen un historial de cambios si una columna desaparece inesperadamente.",
            fr: "La mise en page de la liste appartient à la configuration de la table de la catégorie. Ouvrez les tables dynamiques, choisissez la catégorie et la ressource, puis définissez quelles colonnes standard et dynamiques sont visibles, leur ordre et quelles colonnes peuvent être cherchées ou filtrées. La page d'index s'ouvre toujours sur la première catégorie à moins de la changer, alors assurez-vous que la première catégorie a des données et une mise en page utile. Table Config Logs conserve un historique des changements si une colonne disparaît de façon inattendue.",
            id: "Tata letak daftar dimiliki oleh konfigurasi tabel kategori. Tabel Open Dynamic, pilih kategori dan sumber daya, lalu atur kolom standar dan dinamis mana yang terlihat, urutan mereka, dan kolom mana yang dapat dicari atau disaring. Halaman indeks selalu terbuka pada kategori pertama kecuali Anda mengubahnya, jadi pastikan kategori pertama memiliki data dan tata letak yang berguna. Config Tabel menyimpan riwayat perubahan jika kolom menghilang tak terduga."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Dynamic Tables", vi: "Mở Bảng động" }, path: "company_table_configs_path" },
            { label: { en: "Open Table Config Logs", vi: "Mở Nhật ký cấu hình bảng" }, path: "company_table_config_logs_path" }
          ]
        }
      ]
    },
    {
      slug: "inactive-archived-deleted",
      question: {
        en: "What is the difference between inactive, archived, and deleted?",
        vi: "Sự khác nhau giữa ngừng hoạt động, lưu trữ và đã xóa là gì?",
        es: "¿Cuál es la diferencia entre inactivo, archivado y eliminado?",
        fr: "Quelle est la différence entre inactif, archivé et supprimé?",
        id: "Apa perbedaan antara tidak aktif, diarsipkan, dan dihapus?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Inactive means the record still exists but should not be used in new work; it stays visible where history needs it. Archived means the record is kept for reference and is normally out of the active lists. Deleted is a soft delete: the record is hidden from normal views, but its history and links are retained for audit. None of these is a hard database delete, so a deleted product or customer can still appear on an old order or invoice. Use the lifecycle status that matches the intent, not the most dramatic one.",
            vi: "Ngừng hoạt động nghĩa là bản ghi vẫn tồn tại nhưng không nên dùng cho công việc mới; nó vẫn hiện ở nơi cần lịch sử. Lưu trữ nghĩa là bản ghi được giữ để tham chiếu và thường ra khỏi danh sách đang hoạt động. Đã xóa là xóa mềm: bản ghi bị ẩn khỏi chế độ xem thông thường nhưng lịch sử và liên kết vẫn được giữ để kiểm tra. Không có thao tác xóa cứng cơ sở dữ liệu, nên sản phẩm hoặc khách hàng đã xóa vẫn có thể xuất hiện trên đơn hàng hay hóa đơn cũ. Hãy dùng trạng thái vòng đời đúng với ý định, không phải trạng thái mạnh nhất.",
            es: "Inactivo significa que el registro aún existe pero no debe usarse en trabajos nuevos; permanece visible donde la historia lo necesita. Archivado significa que el registro se conserva como referencia y normalmente está fuera de las listas activas. Eliminado es una eliminación temporal: el registro está oculto de las vistas normales, pero su historial y enlaces se conservan para su auditoría. Ninguno de estos es una eliminación definitiva de la base de datos, por lo que un producto o cliente eliminado aún puede aparecer en un pedido o factura anterior. Utilice el estado del ciclo de vida que coincida con la intención, no el más dramático.",
            fr: "Inactif signifie que l'enregistrement existe encore mais ne doit pas être utilisé dans de nouveaux travaux; il reste visible là où l'histoire en a besoin. Archivé signifie que le document est conservé à titre de référence et qu'il est normalement exclu des listes actives. Supprimé est une suppression douce : l'enregistrement est caché aux vues normales, mais son historique et ses liens sont conservés pour vérification. Aucun de ceux-ci n'est une base de données dure supprimer, de sorte qu'un produit supprimé ou un client peut toujours apparaître sur une ancienne commande ou facture. Utilisez le statut du cycle de vie qui correspond à l'intention, pas le plus dramatique.",
            id: "Tidak aktif berarti catatan masih ada tetapi tidak boleh digunakan dalam pekerjaan baru; itu tetap terlihat di mana sejarah membutuhkannya. Arsip berarti catatan disimpan untuk referensi dan biasanya keluar dari daftar aktif. Dihapus adalah penghapusan yang lembut: catatan tersembunyi dari tampilan normal, tetapi sejarahnya dan link ditahan untuk audit. Tak satu pun dari ini adalah menghapus database keras, sehingga produk atau pelanggan yang dihapus masih dapat muncul pada perintah lama atau faktur. Gunakan status lifecycle yang sesuai dengan tujuan, bukan yang paling dramatis."
          }
        }
      ]
    },
    {
      slug: "customer-versus-user",
      question: {
        en: "What is a customer, and when does it need a User login?",
        vi: "Khách hàng là gì và khi nào cần tài khoản đăng nhập?",
        es: "¿Qué es un cliente y cuándo necesita un inicio de sesión de usuario?",
        fr: "Qu'est-ce qu'un client et quand a-t-il besoin d'une connexion utilisateur ?",
        id: "Apa itu pelanggan, dan kapan perlu login pengguna?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A customer is the person or organisation you sell to; it belongs to your company and anchors orders, invoices, bookings, and visit records. Most customers never need a login: a walk-in can be created at POS with just a name, and a cashier can sell without attaching anyone. Link a customer to a User only when that person must sign in to a customer-facing surface or when your process needs the login identity. A customer without a login is still a full customer for reporting and history.",
            vi: "Khách hàng là cá nhân hoặc tổ chức bạn bán cho; khách hàng thuộc công ty bạn và là điểm neo cho đơn hàng, hóa đơn, lượt đặt và hồ sơ khách đến. Hầu hết khách hàng không cần đăng nhập: khách tại quầy có thể được tạo ở POS chỉ với tên, và thu ngân có thể bán mà không gắn khách. Chỉ liên kết khách hàng với User khi người đó cần đăng nhập vào bề mặt dành cho khách hoặc khi quy trình cần danh tính đăng nhập. Khách hàng không có đăng nhập vẫn là khách hàng đầy đủ cho báo cáo và lịch sử.",
            es: "Un cliente es la persona u organización a la que le vende; pertenece a su empresa y ancla pedidos, facturas, reservas y registros de visitas. La mayoría de los clientes nunca necesitan iniciar sesión: se puede crear una visita sin cita previa en el punto de venta con solo un nombre, y un cajero puede vender sin vincular a nadie. Vincule un cliente a un Usuario solo cuando esa persona deba iniciar sesión en una superficie orientada al cliente o cuando su proceso necesite la identidad de inicio de sesión. Un cliente sin inicio de sesión sigue siendo un cliente completo para informes e historial.",
            fr: "Un client est la personne ou l'organisation à laquelle vous vendez; il appartient à votre entreprise et ancre les commandes, les factures, les réservations et les dossiers de visite. La plupart des clients n'ont jamais besoin d'un login : un walking-in peut être créé à POS avec juste un nom, et un caissier peut vendre sans attacher personne. Lier un client à un Utilisateur seulement lorsque cette personne doit se connecter à une surface orientée vers le client ou lorsque votre processus a besoin de l'identité de connexion. Un client sans connexion est toujours un client complet pour les rapports et l'historique.",
            id: "Seorang pelanggan adalah orang atau organisasi yang Anda jual; itu milik perusahaan Anda dan perintah jangkar, faktur, booking, dan catatan kunjungan. Kebanyakan pelanggan tidak perlu login: walk- in dapat dibuat di POS hanya dengan nama, dan kasir dapat menjual tanpa melampirkan siapa pun. Hubungkan pelanggan ke Pengguna hanya ketika orang itu harus masuk ke penggubah-menghadap permukaan atau ketika proses Anda membutuhkan identitas log masuk. Seorang pelanggan tanpa login masih pelanggan penuh untuk pelaporan dan sejarah."
          }
        }
      ]
    },
    {
      slug: "customer-profiles",
      question: {
        en: "What are customer profiles and subprofiles?",
        vi: "Hồ sơ khách hàng và hồ sơ phụ là gì?",
        es: "¿Qué son los perfiles y subperfiles de clientes?",
        fr: "Quels sont les profils et sous-profils des clients?",
        id: "Apa itu profil pelanggan dan subprofil?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Profiles and subprofiles are extension buckets for per-domain customer details that should not bloat the base customer record. A profile belongs to one customer, and a subprofile belongs to one profile; both are full dynamic resources with their own categories, custom fields, table layouts, and search. Use them for things like a second persona, a household member, a check-up history, or a site-specific detail. They are not duplicates of the customer and do not replace the customer's core name, contact, or order history.",
            vi: "Hồ sơ và hồ sơ phụ là các nhóm mở rộng cho thông tin khách hàng theo từng lĩnh vực, để không làm phình bản ghi khách hàng gốc. Hồ sơ thuộc một khách hàng, hồ sơ phụ thuộc một hồ sơ; cả hai là tài nguyên động đầy đủ với danh mục, trường tùy chỉnh, bố cục bảng và tìm kiếm riêng. Dùng chúng cho các trường hợp như danh tính thứ hai, thành viên hộ gia đình, lịch sử khám hoặc chi tiết theo địa điểm. Chúng không phải bản sao của khách hàng và không thay thế tên, liên hệ hay lịch sử đơn hàng cốt lõi.",
            es: "Los perfiles y subperfiles son grupos de extensión para detalles de clientes por dominio que no deberían inflar el registro base del cliente. Un perfil pertenece a un cliente y un subperfil pertenece a un perfil; Ambos son recursos completamente dinámicos con sus propias categorías, campos personalizados, diseños de tablas y búsqueda. Úsalos para cosas como una segunda persona, un miembro del hogar, un historial de chequeos o un detalle específico del sitio. No son duplicados del cliente y no reemplazan el nombre principal, el contacto o el historial de pedidos del cliente.",
            fr: "Profils et sous-profils sont des seaux d'extension pour les détails clients par domaine qui ne devraient pas gonfler le dossier client de base. Un profil appartient à un client, et un sous-profil appartient à un profil; les deux sont des ressources dynamiques complètes avec leurs propres catégories, des champs personnalisés, des mises en page de table et des recherches. Utilisez-les pour des choses comme une deuxième personne, un membre du ménage, un historique de contrôle ou un détail spécifique au site. Ils ne sont pas des duplicata du client et ne remplacent pas le nom principal, le contact ou l'historique de la commande du client.",
            id: "Profil dan subprofil adalah ember ekstensi untuk rincian pelanggan per- domain yang seharusnya tidak bloat catatan dasar pelanggan. Profil milik satu pelanggan, dan subprofil milik satu profil; keduanya adalah sumber daya dinamis penuh dengan kategori mereka sendiri, bidang kustom, tata letak meja, dan pencarian. Gunakan mereka untuk hal-hal seperti persona kedua, anggota rumah tangga, sejarah check-up, atau detail site- spesifik. Mereka tidak menduplikasi pelanggan dan tidak mengganti nama inti pelanggan, kontak, atau riwayat urutan."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Customer Profiles", vi: "Mở Hồ sơ khách hàng" }, path: "company_customer_profiles_path" },
            { label: { en: "Open Customer Subprofiles", vi: "Mở Hồ sơ phụ khách hàng" }, path: "company_customer_subprofiles_path" }
          ]
        }
      ]
    }
  ]
}
